<?php // EXAMPLE ONLY, not for the live site. A small stand-in that follows the KJT Family Agenda rules and passes the check file.
$db=new PDO('sqlite:'.getenv('FA_DB')); $db->setAttribute(PDO::ATTR_ERRMODE,PDO::ERRMODE_EXCEPTION);
$db->exec('PRAGMA busy_timeout=5000');
foreach(['fam(id TEXT PRIMARY KEY)','dev(id TEXT PRIMARY KEY,fam TEXT,pub TEXT,admin INT,recovery INT,removed INT DEFAULT 0,notice TEXT)','box(id TEXT PRIMARY KEY,fam TEXT,seq INT DEFAULT 0,snap TEXT,snap_upto INT DEFAULT 0)','rights(dev TEXT,box TEXT,PRIMARY KEY(dev,box))','entry(box TEXT,seq INT,eid TEXT,dev TEXT,blob TEXT,PRIMARY KEY(box,seq),UNIQUE(box,eid))','env(n INTEGER PRIMARY KEY AUTOINCREMENT,dev TEXT,blob TEXT)','nonce(dev TEXT,n TEXT,t INT,PRIMARY KEY(dev,n))','slot(id TEXT,side TEXT,blob TEXT,t INT,PRIMARY KEY(id,side))'] as $t)$db->exec("CREATE TABLE IF NOT EXISTS $t");
function out($c,$a){http_response_code($c);header('Content-Type: application/json');header('Cache-Control: no-store');$a['time']=time();echo json_encode($a);exit;}
function bad($c,$e,$x=[]){global $db;if($db->inTransaction())$db->rollBack();out($c,['ok'=>false,'error'=>$e]+$x);}
function q($s,$a=[]){global $db;$r=$db->prepare($s);$r->execute($a);return $r;}
function one($s,$a=[]){return q($s,$a)->fetch(PDO::FETCH_ASSOC);}
function id($v){if(!is_string($v)||!preg_match('/^[0-9a-f]{32}$/D',$v))bad(400,'format');return $v;}
function blob($v,$max){if(!is_string($v)||$v===''||strlen($v)>$max||!preg_match('/^[A-Za-z0-9_-]+$/D',$v))bad(400,'format');return $v;}
function pub($v){$v=blob($v,43);if(strlen($v)!==43)bad(400,'format');return $v;}
function lst($v,$max){if(!is_array($v)||!array_is_list($v)||count($v)>$max)bad(400,'format');return $v;}
function unb($v){return sodium_base642bin($v,SODIUM_BASE64_VARIANT_URLSAFE_NO_PADDING);}
$raw=file_get_contents('php://input'); if(strlen($raw)>1500000)bad(413,'too_big');
$b=json_decode($raw,true); if(!is_array($b))bad(400,'format');
foreach(['op','p']as$k)if(!is_string($b[$k]??null))bad(400,'format');
$op=$b['op'];$p=json_decode($b['p'],true);if(!is_array($p))bad(400,'format');
$db->exec('BEGIN IMMEDIATE'); // everything below is one transaction
function done($a=[]){global $db;$db->exec('COMMIT');out(200,['ok'=>true]+$a);}
function fail($c,$e){global $db;$db->exec('ROLLBACK');out($c,['ok'=>false,'error'=>$e]);}
if($op==='slot.put'||$op==='slot.get'){
  if(!preg_match('/^[0-9a-f]{64}$/D',$p['slot']??'')||!in_array($p['side']??'',['a','b'],true))bad(400,'format');
  q('DELETE FROM slot WHERE t<?',[time()-900]);
  if($op==='slot.put'){ if(one('SELECT 1 FROM slot WHERE id=? AND side=?',[$p['slot'],$p['side']]))fail(409,'used');
    q('INSERT INTO slot VALUES(?,?,?,?)',[$p['slot'],$p['side'],blob($p['blob']??'',8192),time()]);done();}
  $r=one('SELECT blob FROM slot WHERE id=? AND side=?',[$p['slot'],$p['side']]);done(['blob'=>$r['blob']??null]);
}
foreach(['d','n','s']as$k)if(!is_string($b[$k]??null))bad(400,'format');
if(!is_int($b['t']??null))bad(400,'format');
$d=id($b['d']);id($b['n']);$me=one('SELECT * FROM dev WHERE id=?',[$d]);
if($op==='family.create'){if($me)fail(409,'exists');$key=pub($p['device']['pub']??'');if(($p['device']['id']??'')!==$d)bad(400,'format');}
else{if(!$me)fail(401,'auth');$key=$me['pub'];}
$sig=blob($b['s'],86);$msg="KJTFA1\n$op\n$d\n{$b['t']}\n{$b['n']}\n{$b['p']}";
if(strlen($sig)!==86||!sodium_crypto_sign_verify_detached(unb($sig),$msg,unb($key)))fail(401,'auth');
if(abs(time()-$b['t'])>300)fail(401,'clock');
q('DELETE FROM nonce WHERE t<?',[time()-700]);
if(one('SELECT 1 FROM nonce WHERE dev=? AND n=?',[$d,$b['n']]))fail(401,'replay');
q('INSERT INTO nonce VALUES(?,?,?)',[$d,$b['n'],time()]);
if($me&&$me['removed']){$db->exec('COMMIT');out(410,['ok'=>false,'error'=>'removed','notice'=>$me['notice']]);}
$f=$me['fam']??null;
function admin(){global $me;if(!$me['admin'])fail(403,'rights');}
function mydev($i){global $f;$r=one('SELECT * FROM dev WHERE id=? AND fam=? AND removed=0',[id($i),$f]);if(!$r)fail(404,'unknown');return $r;}
function mybox($i){global $f,$d;$r=one('SELECT box.* FROM box JOIN rights ON rights.box=box.id WHERE box.id=? AND box.fam=? AND rights.dev=?',[id($i),$f,$d]);if(!$r)fail(403,'rights');return $r;}
function envs($l){foreach(lst($l,20)as$e){$t=mydev($e['to']??'');if(q('SELECT count(*) FROM env WHERE dev=?',[$t['id']])->fetchColumn()>=50)fail(429,'full');q('INSERT INTO env(dev,blob) VALUES(?,?)',[$t['id'],blob($e['blob']??'',16384)]);}}
function grant($dev,$boxes){global $f;foreach(lst($boxes,20)as$x){if(!one('SELECT 1 FROM box WHERE id=? AND fam=?',[id($x),$f]))fail(404,'unknown');q('INSERT OR IGNORE INTO rights VALUES(?,?)',[$dev,$x]);}}
switch($op){
case 'family.create':
  $f=bin2hex(random_bytes(16));q('INSERT INTO fam VALUES(?)',[$f]);
  $rid=id($p['recovery']['id']??'');$rp=pub($p['recovery']['pub']??'');$bx=lst($p['boxes']??null,20);
  if($rid===$d||one('SELECT 1 FROM dev WHERE id=?',[$rid]))fail(409,'exists');
  q('INSERT INTO dev(id,fam,pub,admin,recovery) VALUES(?,?,?,1,0)',[$d,$f,$key]);q('INSERT INTO dev(id,fam,pub,admin,recovery) VALUES(?,?,?,1,1)',[$rid,$f,$rp]);
  foreach($bx as$x){if(one('SELECT 1 FROM box WHERE id=?',[id($x)]))fail(409,'exists');q('INSERT INTO box(id,fam) VALUES(?,?)',[$x,$f]);}
  grant($d,$bx);grant($rid,$bx);envs($p['envelopes']??[]);done();
case 'box.add':admin();$x=id($p['box']??'');
  if(one('SELECT 1 FROM box WHERE id=?',[$x]))fail(409,'exists');
  if(q('SELECT count(*) FROM box WHERE fam=?',[$f])->fetchColumn()>=20)fail(429,'full');
  q('INSERT INTO box(id,fam) VALUES(?,?)',[$x,$f]);
  foreach(q('SELECT id FROM dev WHERE fam=? AND admin=1 AND removed=0',[$f])->fetchAll(PDO::FETCH_COLUMN)as$a)grant($a,[$x]);
  envs($p['envelopes']??[]);done();
case 'box.remove':admin();$x=mybox($p['box']??'')['id'];foreach(['entry','rights']as$t)q("DELETE FROM $t WHERE box=?",[$x]);q('DELETE FROM box WHERE id=?',[$x]);done();
case 'device.add':admin();$i=id($p['id']??'');$k=pub($p['pub']??'');$ad=$p['admin']??null;$rc=$p['recovery']??false;
  if(!is_bool($ad)||!is_bool($rc)||($rc&&!$ad))bad(400,'format');
  if(one('SELECT 1 FROM dev WHERE id=?',[$i]))fail(409,'exists');
  if(q('SELECT count(*) FROM dev WHERE fam=? AND removed=0',[$f])->fetchColumn()>=20)fail(429,'full');
  if($rc)foreach(q('SELECT id FROM dev WHERE fam=? AND recovery=1 AND removed=0',[$f])->fetchAll(PDO::FETCH_COLUMN)as$o){q('UPDATE dev SET removed=1 WHERE id=?',[$o]);q('DELETE FROM rights WHERE dev=?',[$o]);q('DELETE FROM env WHERE dev=?',[$o]);}
  q('INSERT INTO dev(id,fam,pub,admin,recovery) VALUES(?,?,?,?,?)',[$i,$f,$k,(int)$ad,(int)$rc]);
  grant($i,$ad?q('SELECT id FROM box WHERE fam=?',[$f])->fetchAll(PDO::FETCH_COLUMN):($p['boxes']??null));envs($p['envelopes']??[]);done();
case 'device.remove':admin();$t=mydev($p['id']??'');
  if($t['recovery'])fail(403,'rights');
  if($t['admin']&&!one('SELECT 1 FROM dev WHERE fam=? AND admin=1 AND recovery=0 AND removed=0 AND id<>?',[$f,$t['id']]))fail(409,'last_parent');
  q('UPDATE dev SET removed=1,notice=? WHERE id=?',[blob($p['notice']??'',4096),$t['id']]);q('DELETE FROM rights WHERE dev=?',[$t['id']]);q('DELETE FROM env WHERE dev=?',[$t['id']]);
  envs($p['envelopes']??[]);done();
case 'device.list':admin();done(['devices'=>array_map(fn($r)=>['id'=>$r['id'],'pub'=>$r['pub'],'admin'=>(bool)$r['admin'],'recovery'=>(bool)$r['recovery']],q('SELECT * FROM dev WHERE fam=? AND removed=0 ORDER BY id',[$f])->fetchAll(PDO::FETCH_ASSOC))]);
case 'env.put':admin();envs($p['envelopes']??null);done();
case 'env.ack':if(!is_int($p['upto']??null))bad(400,'format');q('DELETE FROM env WHERE dev=? AND n<=?',[$d,$p['upto']]);done();
case 'push':$x=mybox($p['box']??'');$s=$x['seq'];$acc=[];
  $l=lst($p['entries']??null,100);
  $have=q('SELECT coalesce(sum(length(blob)),0) FROM entry JOIN box ON box.id=entry.box WHERE box.fam=?',[$f])->fetchColumn()+q('SELECT coalesce(sum(length(snap)),0) FROM box WHERE fam=?',[$f])->fetchColumn();
  foreach($l as$e){$i=id($e['id']??'');$bl=blob($e['blob']??'',65536);
    if($r=one('SELECT seq FROM entry WHERE box=? AND eid=?',[$x['id'],$i])){$acc[$i]=$r['seq'];continue;}
    $have+=strlen($bl);if($have>10485760)fail(429,'full');
    $s++;q('INSERT INTO entry VALUES(?,?,?,?,?)',[$x['id'],$s,$i,$d,$bl]);$acc[$i]=$s;}
  q('UPDATE box SET seq=? WHERE id=?',[$s,$x['id']]);done(['seqs'=>(object)$acc]);
case 'snapshot':admin();$x=mybox($p['box']??'');$u=$p['upto']??null;
  if(!is_int($u))bad(400,'format');if($u<=$x['snap_upto']||$u>$x['seq'])fail(409,'stale');
  q('UPDATE box SET snap=?,snap_upto=? WHERE id=?',[blob($p['blob']??'',1048576),$u,$x['id']]);q('DELETE FROM entry WHERE box=? AND seq<=?',[$x['id'],$u]);done();
case 'pull':$since=$p['since']??[];if(!is_array($since))bad(400,'format');$o=[];
  foreach(q('SELECT box.* FROM box JOIN rights ON rights.box=box.id WHERE rights.dev=? ORDER BY box.id',[$d])->fetchAll(PDO::FETCH_ASSOC)as$x){
    $n=$since[$x['id']]??0;if(!is_int($n)||$n<0)bad(400,'format');$r=[];
    if($n<$x['snap_upto']){$r['snapshot']=['upto'=>(int)$x['snap_upto'],'blob'=>$x['snap']];$n=$x['snap_upto'];}
    $es=q('SELECT seq,eid AS id,dev,blob FROM entry WHERE box=? AND seq>? ORDER BY seq LIMIT 101',[$x['id'],$n])->fetchAll(PDO::FETCH_ASSOC);
    $r['more']=count($es)>100;$es=array_slice($es,0,100);foreach($es as&$e)$e['seq']=(int)$e['seq'];unset($e);
    $r['entries']=$es;$o[$x['id']]=$r;}
  $en=q('SELECT n,blob FROM env WHERE dev=? ORDER BY n LIMIT 50',[$d])->fetchAll(PDO::FETCH_ASSOC);foreach($en as&$e)$e['n']=(int)$e['n'];unset($e);
  done(['boxes'=>(object)$o,'envelopes'=>$en]);
case 'family.delete':admin();
  foreach(['env','rights','nonce']as$t)q("DELETE FROM $t WHERE dev IN(SELECT id FROM dev WHERE fam=?)",[$f]);q('DELETE FROM entry WHERE box IN(SELECT id FROM box WHERE fam=?)',[$f]);
  foreach(['dev','box']as$t)q("DELETE FROM $t WHERE fam=?",[$f]);q('DELETE FROM fam WHERE id=?',[$f]);done();
}
fail(400,'format');
