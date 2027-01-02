// Ready-made things to tap, so that nobody has to type much.

/// Every group: its name, what shows first, and everything in small parts, so that similar things stand together. A thing may stand in two groups; its own one comes first.
const shelves = <(String, List<String>, List<(String, List<String>)>)>[
  ('Vegetables', ['Potatoes', 'Tomatoes', 'Cucumbers', 'Onions', 'Garlic', 'Carrots', 'Lettuce', 'Peppers', 'Parsley'], [
    ('Roots and onions', ['Potatoes', 'Sweet potatoes', 'Carrots', 'Onions', 'Green onions', 'Garlic', 'Leeks', 'Beetroot', 'Radishes', 'Ginger', 'Yuca']),
    ('Tomatoes, peppers and squash', ['Tomatoes', 'Cucumbers', 'Peppers', 'Aubergines', 'Courgettes', 'Koussa', 'Pumpkin', 'Chillies', 'Jalapeños', 'Piquillo peppers', 'Tomatillos']),
    ('Salad and greens', ['Lettuce', 'Rocket', 'Spinach', 'Kale', 'Cabbage', 'Molokhia', 'Dried molokhia', 'Vine leaves']),
    ('More vegetables', ['Broccoli', 'Cauliflower', 'Mushrooms', 'Porcini mushrooms', 'Okra', 'Green beans', 'Peas', 'Sweetcorn', 'Asparagus', 'Artichokes', 'Celery']),
    ('Herbs', ['Parsley', 'Mint', 'Fresh coriander', 'Dill', 'Basil', 'Rosemary', 'Thyme', 'Oregano', 'Sage', 'Chives', 'Bay leaves', 'Curry leaves', 'Lemongrass']),
  ]),
  ('Fruit', ['Apples', 'Bananas', 'Oranges', 'Lemons', 'Grapes', 'Pears', 'Strawberries', 'Watermelon', 'Avocados'], [
    ('Everyday fruit', ['Apples', 'Pears', 'Bananas', 'Grapes', 'Avocados']),
    ('Citrus', ['Oranges', 'Mandarins', 'Lemons', 'Limes', 'Grapefruit']),
    ('Berries', ['Strawberries', 'Blueberries', 'Raspberries', 'Cherries']),
    ('Melons, peaches and plums', ['Watermelon', 'Melon', 'Peaches', 'Plums', 'Loquats', 'Green almonds']),
    ('From warm countries', ['Dates', 'Figs', 'Pomegranate', 'Mangoes', 'Pineapple', 'Papaya', 'Kiwi', 'Passion fruit', 'Dragon fruit', 'Custard apple', 'Prickly pears', 'Plantains', 'Coconut', 'Guavas', 'Lychees', 'Persimmons', 'Quinces', 'Starfruit']),
  ]),
  ('Milk and eggs', ['Milk', 'Eggs', 'Butter', 'Yoghurt', 'Labneh', 'Cream'], [
    ('Milk and yoghurt', ['Milk', 'Laban', 'Kefir', 'Yoghurt', 'Greek yoghurt', 'Labneh']),
    ('Cream and butter', ['Butter', 'Ghee', 'Cream', 'Whipping cream', 'Sour cream', 'Ashta', 'Condensed milk', 'Evaporated milk']),
    ('Eggs', ['Eggs']),
  ]),
  ('Cheese', ['Cheese', 'Halloumi', 'Akkawi', 'Nabulsi cheese', 'Feta', 'Shanklish', 'Mozzarella', 'Parmigiano Reggiano', 'Cheddar'], [
    ('Middle Eastern and white cheese', ['Halloumi', 'Akkawi', 'Nabulsi cheese', 'Baladi cheese', 'White cheese', 'Jibneh arabieh', 'Majdouleh', 'String cheese', 'Areesh', 'Shanklish', 'Labneh balls', 'Feta', 'Kashkaval', 'Paneer', 'Queso fresco']),
    ('Italian cheese', ['Mozzarella', 'Burrata', 'Ricotta', 'Mascarpone', 'Parmigiano Reggiano', 'Grana Padano', 'Pecorino', 'Gorgonzola']),
    ('Sliced and hard cheese', ['Cheese', 'Cheese slices', 'Grated cheese', 'Cheddar', 'Gouda', 'Emmenthal', 'Gruyère', 'Manchego']),
    ('Soft cheese and spreads', ['Cream cheese', 'Kiri', 'Boursin', 'Cottage cheese', 'Brie', 'Goat’s cheese', 'Blue cheese']),
  ]),
  ('Bread', ['Bread', 'Pita', 'Flat bread', 'Egyptian bread', 'Saj bread', 'Naan', 'Toast bread', 'Rolls', 'Baguette'], [
    ('Arabic breads', ['Pita', 'Egyptian bread', 'Flat bread', 'Saj bread', 'Ka’ak', 'Taboun bread']),
    ('More flat breads', ['Naan', 'Garlic naan', 'Butter naan', 'Roghni naan', 'Roti', 'Tandoori roti', 'Paratha', 'Kulcha', 'Sheermal', 'Sangak', 'Barbari', 'Taftoon', 'Lavash', 'Tortillas', 'Corn tortillas', 'Wraps']),
    ('Loaves and toast', ['Bread', 'Toast bread', 'Wholemeal bread', 'Sourdough', 'Rye bread', 'Baguette', 'Ciabatta', 'Focaccia']),
    ('Rolls and buns', ['Rolls', 'Burger buns', 'Bagels']),
    ('Crisp breads and dough', ['Breadsticks', 'Rusks', 'Breadcrumbs', 'Taco shells', 'Tostadas', 'Pizza dough', 'Empanada dough']),
  ]),
  ('Savoury pies and tarts', ['Quiche', 'Spinach pie', 'Cheese pie', 'Meat pie', 'Chicken pie', 'Vegetable tart', 'Za’atar manakish', 'Spinach fatayer'], [
    ('Quiches and savoury tarts', ['Quiche', 'Quiche Lorraine', 'Spinach quiche', 'Cheese tart', 'Tomato tart', 'Onion tart', 'Mushroom tart', 'Vegetable tart']),
    ('Savoury pies', ['Meat pie', 'Chicken pie', 'Tourtière', 'Shepherd’s pie', 'Fish pie', 'Cheese pie', 'Spinach pie', 'Leek pie', 'Vegetable pie']),
    ('Manakish, fatayer and small pastries', ['Za’atar manakish', 'Cheese manakish', 'Lahm bi ajeen', 'Spinach fatayer', 'Cheese fatayer', 'Meat fatayer', 'Sambousek', 'Cheese rolls', 'Sausage rolls', 'Empanadas', 'Samosas', 'Spring rolls']),
  ]),
  ('Chicken and poultry', ['Whole chicken', 'Boneless chicken', 'Chicken breast', 'Chicken legs', 'Chicken thighs', 'Chicken wings', 'Minced chicken', 'Turkey', 'Duck'], [
    ('Chicken', ['Whole chicken', 'Boneless chicken', 'Chicken breast', 'Chicken legs', 'Chicken thighs', 'Chicken drumsticks', 'Chicken wings', 'Chicken tenders', 'Minced chicken', 'Shish tawook']),
    ('Turkey and others', ['Turkey', 'Turkey breast', 'Duck', 'Quail']),
  ]),
  ('Meat', ['Minced beef', 'Steak', 'Filet mignon', 'Stewing beef', 'Beef roast', 'Lamb chops', 'Minced lamb', 'Kafta', 'Sausages'], [
    ('Steaks', ['Steak', 'Filet mignon', 'Beef fillet', 'Sirloin steak', 'Rib-eye steak', 'Tomahawk steak']),
    ('Beef', ['Minced beef', 'Stewing beef', 'Beef cubes', 'Beef strips', 'Beef roast', 'Brisket', 'Short ribs', 'Veal', 'Burgers', 'Liver', 'Bone marrow']),
    ('Lamb', ['Lamb chops', 'Leg of lamb', 'Lamb shoulder', 'Lamb shanks', 'Rack of lamb', 'Lamb cubes', 'Minced lamb']),
    ('Sausages and pork', ['Sausages', 'Italian sausage', 'Makanek', 'Pork chops']),
    ('Prepared meat', ['Kafta', 'Kibbeh', 'Kibbeh nayyeh', 'Shawarma meat', 'Awarma']),
    ('Raw and very thin', ['Beef tartare', 'Beef carpaccio']),
  ]),
  ('Ham and cold cuts', ['Ham', 'Turkey slices', 'Salami', 'Mortadella', 'Prosciutto di Parma', 'Coppa', 'Bresaola', 'Serrano ham', 'Pastrami'], [
    ('Ham', ['Ham', 'Prosciutto di Parma', 'Serrano ham', 'Speck', 'Bacon', 'Pancetta']),
    ('Salami and sausage', ['Salami', 'Pepperoni', 'Chorizo', 'Mortadella', 'Sujuk', 'Hot dogs']),
    ('Sliced meat', ['Cold cuts', 'Turkey slices', 'Smoked turkey', 'Roast beef slices', 'Corned beef', 'Pastrami', 'Basturma', 'Bresaola', 'Coppa']),
    ('Spreads', ['Pâté']),
  ]),
  ('Fish and seafood', ['White fish', 'Salmon', 'Smoked salmon', 'Tuna', 'Sardines', 'Shrimps', 'Squid', 'Octopus', 'Mussels'], [
    ('Fresh fish', ['White fish', 'Salmon', 'Tuna steak', 'Grouper', 'Sea bass', 'Sea bream', 'Cod', 'Haddock', 'Trout', 'Snapper', 'Tilapia', 'Mackerel', 'Halibut', 'Kingfish', 'Fresh sardines', 'Herring']),
    ('Seafood', ['Shrimps', 'Squid', 'Octopus', 'Mussels', 'Crab', 'Lobster', 'Scallops', 'Clams', 'Oysters']),
    ('Canned and smoked', ['Tuna', 'Sardines', 'Anchovies', 'Tinned salmon', 'Smoked salmon', 'Gravlax', 'Smoked trout', 'Smoked mackerel']),
    ('Caviar', ['Black caviar', 'Red caviar', 'Fish roe', 'Bottarga', 'Taramasalata']),
    ('Tartare and sushi', ['Salmon tartare', 'Tuna tartare', 'Fish tartare', 'Ceviche', 'Sushi', 'Sashimi']),
    ('Ready to cook', ['Fish cakes', 'Fish fingers', 'Crab sticks']),
  ]),
  ('Dry food', ['Rice', 'Pasta', 'Flour', 'Sugar', 'Breakfast cereal', 'Red lentils', 'Chickpeas', 'Bulgur', 'Jam'], [
    ('Rice', ['Rice', 'Basmati rice', 'Jasmine rice', 'Brown rice', 'Risotto rice', 'Paella rice']),
    ('Pasta', ['Pasta', 'Spaghetti', 'Penne', 'Fusilli', 'Farfalle', 'Tagliatelle', 'Bucatini', 'Vermicelli', 'Orzo', 'Lasagne sheets', 'Ravioli', 'Tortellini', 'Gnocchi']),
    ('Beans and lentils', ['Red lentils', 'Lentils', 'Green lentils', 'Chickpeas', 'Tinned chickpeas', 'Beans', 'Black beans', 'Kidney beans', 'Cannellini beans', 'Pinto beans', 'Refried beans', 'Fava beans', 'Lupin beans', 'Split peas', 'Hominy']),
    ('Grains', ['Bulgur', 'Couscous', 'Maftoul', 'Moghrabieh', 'Freekeh', 'Quinoa', 'Barley', 'Semolina', 'Polenta']),
    ('Flour and baking', ['Flour', 'Masa flour', 'Arepa flour', 'Cornflour', 'Sugar', 'Icing sugar', 'Baking powder', 'Baking soda', 'Yeast', 'Cocoa']),
    ('Breakfast', ['Breakfast cereal', 'Oats']),
    ('Dried dairy and others', ['Jameed', 'Kishk', 'Tofu', 'Tempeh']),
    ('Jams', ['Jam', 'Apricot jam', 'Strawberry jam', 'Fig jam', 'Quince jam', 'Rose petal jam', 'Orange marmalade', 'Bitter orange jam', 'Date jam', 'Mulberry jam', 'Cherry jam', 'Raspberry jam', 'Blueberry jam', 'Grape jam', 'Pumpkin jam', 'Aubergine jam']),
    ('Honey and spreads', ['Honey', 'Peanut butter', 'Nut butter', 'Maple syrup', 'Molasses', 'Date molasses']),
  ]),
  ('Spices and sauces', ['Salt', 'Black pepper', 'Spices', 'Olive oil', 'Tomato paste', 'Tomato passata', 'Ketchup', 'Hummus', 'Pickles'], [
    ('Oils', ['Olive oil', 'Oil', 'Truffle oil', 'Sesame oil', 'Coconut oil']),
    ('Vinegars', ['Vinegar', 'Balsamic vinegar', 'Rice vinegar', 'Sherry vinegar']),
    ('Salt and spices', ['Salt', 'Black pepper', 'Spices', 'Seven spices', 'Za’atar', 'Sumac', 'Cumin', 'Turmeric', 'Paprika', 'Smoked paprika', 'Cinnamon', 'Cardamom', 'Cloves', 'Nutmeg', 'Saffron', 'Coriander seeds', 'Ground coriander', 'Chilli flakes', 'Dried chillies', 'Aleppo pepper', 'Dried mint', 'Dried limes', 'Mahlab', 'Mastic', 'Dukkah', 'Musakhan spice', 'Maqluba spice', 'Tamarind', 'Achiote', 'Chipotle', 'Aji amarillo']),
    ('Tomato', ['Tomato passata', 'Tomato paste', 'Tinned tomatoes', 'Sun-dried tomatoes', 'Pasta sauce']),
    ('Sauces', ['Ketchup', 'Mayonnaise', 'Mustard', 'Soy sauce', 'Hot sauce', 'Pesto', 'Salsa', 'Chimichurri', 'Mole sauce', 'Red pepper paste', 'Stock']),
    ('Dips and mezze', ['Hummus', 'Mutabbal', 'Baba ganoush', 'Muhammara', 'Toum', 'Guacamole', 'Tahini', 'Tabbouleh', 'Fattoush', 'Stuffed vine leaves', 'Gazpacho']),
    ('Pickles and olives', ['Olives', 'Pickles', 'Pickled turnips', 'Makdous', 'Capers']),
    ('Molasses and blossom water', ['Pomegranate molasses', 'Grape molasses', 'Carob molasses', 'Orange blossom water', 'Rose water', 'Vanilla']),
  ]),
  ('Cakes and sweets', ['Cake', 'Biscuits', 'Chocolate', 'Ice cream', 'Croissants', 'Doughnuts', 'Birthday cake', 'Baklava', 'Fruit tart', 'Pecan tart'], [
    ('Cakes', ['Cake', 'Birthday cake', 'Chocolate cake', 'Cheesecake', 'Carrot cake', 'Sponge cake', 'Fruit cake', 'Red velvet cake', 'Black forest cake', 'Lemon cake', 'Marble cake', 'Honey cake', 'Coffee cake', 'Swiss roll', 'Cupcakes', 'Muffins', 'Brownies', 'Gingerbread', 'Panettone']),
    ('Sweet tarts', ['Tart', 'Fruit tart', 'Mini fruit tarts', 'Mixed berry tart', 'Strawberry tart', 'Raspberry tart', 'Blueberry tart', 'Lemon tart', 'Apple tart', 'Pear tart', 'Apricot tart', 'Tarte Tatin', 'Chocolate tart', 'Custard tart', 'Almond tart', 'Pecan tart', 'Butter tarts']),
    ('Sweet pies', ['Pie', 'Apple pie', 'Cherry pie', 'Blueberry pie', 'Peach pie', 'Rhubarb pie', 'Pumpkin pie', 'Pecan pie', 'Lemon meringue pie', 'Key lime pie', 'Sugar pie']),
    ('Desserts', ['Tiramisu', 'Crème brûlée', 'Cannoli', 'Panna cotta', 'Chocolate mousse', 'Crème caramel', 'Profiteroles', 'Éclairs', 'Macarons', 'Pudding', 'Jelly']),
    ('Middle Eastern sweets', ['Baklava', 'Kunafa', 'Maamoul', 'Barazek', 'Ghraybeh', 'Namoura', 'Qatayef', 'Awameh', 'Halawet el-jibn', 'Znoud el-sit', 'Mafroukeh', 'Karabij with natef', 'Sfouf', 'Meghli', 'Rice pudding', 'Muhallabia', 'Turkish delight', 'Sesame brittle', 'Pistachio brittle', 'Halva']),
    ('Pastries and breakfast', ['Croissants', 'Doughnuts', 'Cinnamon rolls', 'Churros', 'Waffles', 'Pancakes', 'Biscuits', 'Ladyfingers']),
    ('Chocolate, candy and ice cream', ['Chocolate', 'Dark chocolate', 'Candy', 'Lollipops', 'Chewing gum', 'Marshmallows', 'Marzipan', 'Dulce de leche', 'Guava paste', 'Ice cream', 'Ice lollies']),
    ('For the party', ['Cake candles']),
  ]),
  ('Nuts and dried fruit', ['Nuts', 'Almonds', 'Pistachios', 'Cashews', 'Walnuts', 'Hazelnuts', 'Peanuts', 'Raisins', 'Pine nuts'], [
    ('Nuts', ['Nuts', 'Almonds', 'Pistachios', 'Cashews', 'Walnuts', 'Hazelnuts', 'Peanuts', 'Pine nuts', 'Pecans', 'Brazil nuts', 'Macadamia nuts', 'Chestnuts']),
    ('Seeds', ['Sunflower seeds', 'Pumpkin seeds', 'Sesame seeds', 'Flax seeds', 'Hemp seeds', 'Chia seeds', 'Mixed seeds']),
    ('Dried fruit', ['Raisins', 'Dried apricots', 'Dried figs', 'Prunes', 'Dried cranberries']),
  ]),
  ('Snacks', ['Crisps', 'Popcorn', 'Crackers', 'Granola bars', 'Nut bars'], [
    ('Snacks', ['Crisps', 'Popcorn', 'Crackers', 'Granola bars', 'Nut bars']),
  ]),
  ('Drinks', ['Water', 'Juice', 'Coffee', 'Tea', 'Sparkling water', 'Arabic coffee', 'Plant milk', 'Wine'], [
    ('Cold drinks', ['Water', 'Sparkling water', 'Juice', 'Sparkling juice', 'Jallab', 'Wine']),
    ('Coffee and tea', ['Coffee', 'Arabic coffee', 'Espresso', 'Decaf coffee', 'Tea', 'Herbal tea', 'Yerba mate']),
    ('Plant milk', ['Plant milk', 'Oat milk', 'Soy milk', 'Almond milk', 'Coconut milk']),
  ]),
  ('Frozen', ['Frozen vegetables', 'Chips', 'Pizza', 'Pastry sheets', 'Frozen berries', 'Frozen fish fillets', 'Dumplings'], [
    ('Frozen vegetables and fruit', ['Frozen vegetables', 'Frozen peas', 'Frozen spinach', 'Frozen berries', 'Edamame']),
    ('Ready to bake', ['Chips', 'Pizza', 'Pastry sheets', 'Puff pastry', 'Filo pastry', 'Dumplings', 'Falafel']),
    ('Frozen fish', ['Frozen fish fillets', 'Frozen prawns']),
  ]),
  ('Fasting food', ['Lentils', 'Red lentils', 'Chickpeas', 'Beans', 'Bulgur', 'Hummus', 'Tahini', 'Olives', 'Plant milk'], [
    ('Beans and grains', ['Lentils', 'Red lentils', 'Green lentils', 'Chickpeas', 'Tinned chickpeas', 'Beans', 'Fava beans', 'Bulgur', 'Rice', 'Pasta', 'Quinoa', 'Couscous', 'Oats', 'Tofu', 'Tempeh', 'Edamame']),
    ('Dips and ready food', ['Hummus', 'Mutabbal', 'Baba ganoush', 'Muhammara', 'Falafel', 'Stuffed vine leaves', 'Tabbouleh', 'Lentil soup', 'Olives', 'Pickles', 'Mushrooms']),
    ('Sweet and spreads', ['Halva', 'Tahini', 'Peanut butter', 'Nut butter', 'Jam', 'Honey', 'Dates', 'Dark chocolate']),
    ('Nuts and seeds', ['Nuts', 'Almonds', 'Walnuts', 'Cashews', 'Flax seeds', 'Hemp seeds', 'Chia seeds', 'Nut bars']),
    ('Instead of milk', ['Plant milk', 'Oat milk', 'Soy milk', 'Almond milk', 'Coconut milk', 'Plant yoghurt']),
  ]),
  ('Cleaning', ['Washing powder', 'Washing-up liquid', 'Dishwasher tablets', 'Bin bags', 'Sponges', 'Bleach'], [
    ('Laundry', ['Washing powder', 'Laundry liquid', 'Stain remover', 'Fabric softener']),
    ('Dishes', ['Washing-up liquid', 'Dishwasher tablets', 'Sponges']),
    ('House', ['Surface cleaner', 'Glass cleaner', 'Toilet cleaner', 'Bleach', 'Mop refills', 'Gloves', 'Bin bags', 'Recycling bags']),
  ]),
  ('Kitchen things', ['Paper towels', 'Foil', 'Baking paper', 'Cling film', 'Freezer bags', 'Food containers', 'Napkins'], [
    ('Wrapping and keeping', ['Foil', 'Baking paper', 'Cling film', 'Freezer bags', 'Food containers']),
    ('Paper and party', ['Paper towels', 'Napkins', 'Paper plates', 'Paper cups', 'Straws']),
  ]),
  ('Bathroom', ['Toilet paper', 'Soap', 'Shampoo', 'Toothpaste', 'Toothbrushes', 'Tissues', 'Shower gel', 'Deodorant'], [
    ('Washing and hair', ['Soap', 'Hand wash', 'Shower gel', 'Shampoo', 'Conditioner', 'Razors', 'Shaving cream']),
    ('Teeth', ['Toothpaste', 'Toothbrushes', 'Floss', 'Mouthwash']),
    ('Paper and care', ['Toilet paper', 'Tissues', 'Cotton pads', 'Sanitary pads', 'Tampons', 'Deodorant', 'Moisturiser', 'Sunscreen', 'Lip balm', 'Hand sanitiser']),
  ]),
  ('Medicines', ['Plasters', 'Pain and fever relief', 'Cold and flu medicine', 'Cough syrup', 'Throat lozenges', 'Nose spray', 'Saline', 'Vitamins', 'Prescription to collect'], [
    ('Cold and throat', ['Cold and flu medicine', 'Cough syrup', 'Throat lozenges', 'Nose spray', 'Saline']),
    ('Pain, fever and allergy', ['Pain and fever relief', 'Children’s fever syrup', 'Allergy tablets']),
    ('Stomach and travel', ['Stomach remedy', 'Rehydration salts', 'Travel sickness tablets']),
    ('First aid', ['Plasters', 'Bandages', 'Gauze', 'Medical tape', 'Antiseptic', 'Burn cream', 'Insect bite cream', 'Instant cold packs', 'Thermometer', 'Hot water bottle']),
    ('Eyes, ears and others', ['Eye drops', 'Contact lens solution', 'Ear drops', 'Vitamins', 'Prescription to collect']),
  ]),
  ('Baby', ['Nappies', 'Baby wipes', 'Baby food'], [
    ('Baby', ['Nappies', 'Baby wipes', 'Nappy cream', 'Baby food', 'Baby shampoo', 'Bibs', 'Bottle brushes', 'Changing mats']),
  ]),
  ('School and office', ['Notebooks', 'Pencils', 'Pens', 'Paper', 'Eraser', 'Glue stick', 'Scissors', 'Folders', 'Printer ink'], [
    ('Writing and drawing', ['Pens', 'Pencils', 'Colouring pencils', 'Markers', 'Highlighters', 'Eraser', 'Sharpener']),
    ('Paper', ['Notebooks', 'Paper', 'Sticky notes', 'Envelopes', 'Cards', 'Labels', 'Stamps', 'Planner']),
    ('Desk', ['Glue stick', 'Sticky tape', 'Scissors', 'Ruler', 'Stapler', 'Staples', 'Paper clips', 'Hole punch', 'Folders', 'Binders', 'Calculator']),
    ('Office', ['Printer ink', 'Desk lamp', 'Desk chair', 'Whiteboard', 'Whiteboard markers', 'Paper shredder', 'Briefcase']),
    ('For school', ['School bag', 'Pencil case', 'Lunch box', 'Lunch bags', 'Water bottle']),
  ]),
  ('Electronics', ['Charger', 'Charging cable', 'Batteries', 'Headphones', 'HDMI cable', 'USB-C to USB-C cable', 'Mouse', 'Keyboard', 'Printer ink'], [
    ('Cables and adapters', ['Charging cable', 'USB-C to USB-C cable', 'USB-C to USB-A cable', 'USB-C to Lightning cable', 'Micro USB cable', 'HDMI cable', 'USB-C to HDMI cable', 'DisplayPort cable', 'Network cable', 'Audio cable', 'USB hub', 'Adapter']),
    ('Phone', ['Phone', 'Charger', 'Power bank', 'Earbuds', 'Headphones', 'Phone case', 'Screen protector']),
    ('Computer', ['Laptop', 'Laptop bag', 'Laptop stand', 'Laptop charger', 'Tablet', 'Mouse', 'Mouse pad', 'Keyboard', 'Monitor', 'Webcam', 'USB stick', 'Memory card', 'External hard drive']),
    ('Printer', ['Printer', 'Printer ink', 'Toner']),
    ('Privacy and safety', ['Faraday bag', 'Faraday box', 'Webcam cover', 'Privacy screen', 'Card sleeve', 'Security key', 'Paper shredder', 'Small safe']),
    ('For the home', ['TV', 'Remote control', 'Speaker', 'Router', 'Power bar', 'Extension lead', 'Batteries', 'Light bulbs']),
    ('Small kitchen machines', ['Kettle', 'Toaster', 'Blender', 'Coffee maker', 'Microwave', 'Vacuum cleaner']),
  ]),
  ('Clothes', ['Socks', 'Underwear', 'T-shirts', 'Trousers', 'Shirt', 'Shoes', 'Belt', 'Pyjamas', 'Coat'], [
    ('Every day', ['Underwear', 'Socks', 'Tights', 'T-shirts', 'Shirt', 'Blouse', 'Jumper', 'Trousers', 'Jeans', 'Shorts', 'Dress', 'Skirt', 'Pyjamas']),
    ('Warm and rainy', ['Coat', 'Jacket', 'Raincoat', 'Vest', 'Hat', 'Toque', 'Scarf', 'Winter gloves', 'Umbrella']),
    ('Smart', ['Suit', 'Tie', 'Belt']),
    ('Shoes', ['Shoes', 'Trainers', 'Boots', 'Sandals', 'Slippers']),
    ('For school and sports', ['School uniform', 'Cap', 'Swimsuit']),
  ]),
  ('Home and light', ['Light bulbs', 'Batteries', 'Candles', 'Matches', 'Extension lead'], [
    ('Light', ['Light bulbs', 'Candles', 'Matches', 'Torch']),
    ('Home', ['Batteries', 'Extension lead', 'Hooks', 'Filters']),
  ]),
  ('Tools', ['Screws', 'Nails', 'Hammer', 'Screwdriver', 'Drill', 'Pliers', 'Glue', 'Duct tape', 'Paint'], [
    ('Hand tools', ['Hammer', 'Screwdriver', 'Pliers', 'Spanner', 'Allen keys', 'Saw', 'Chisel', 'Utility knife', 'Tape measure', 'Spirit level', 'Toolbox', 'Ladder', 'Work gloves']),
    ('Drill', ['Drill', 'Drill bits']),
    ('Screws and fixings', ['Screws', 'Nails', 'Wall plugs', 'Cable ties', 'Rope', 'Padlock']),
    ('Glue and tape', ['Glue', 'Silicone', 'Filler', 'Duct tape', 'Masking tape']),
    ('Painting', ['Paint', 'Paintbrush', 'Paint roller', 'Sandpaper']),
  ]),
  ('Garden', ['Garden soil', 'Seeds', 'Plants', 'Fertiliser', 'Hose', 'Rake', 'Spade', 'Secateurs', 'Barbecue charcoal'], [
    ('Plants', ['Plants', 'Seeds', 'Bulbs', 'Garden soil', 'Flower pots', 'Fertiliser', 'Grass seed', 'Weed killer']),
    ('Garden tools', ['Hose', 'Sprinkler', 'Watering can', 'Rake', 'Spade', 'Secateurs', 'Hedge trimmer', 'Lawn mower', 'Wheelbarrow', 'Garden gloves']),
    ('Outside', ['Barbecue charcoal', 'Firewood', 'Insect spray']),
  ]),
  ('Pets', ['Cat food', 'Dog food', 'Cat litter', 'Pet treats'], [
    ('Pets', ['Cat food', 'Dog food', 'Pet treats', 'Cat litter', 'Waste bags', 'Birdseed', 'Pet shampoo']),
  ]),
];
final goods = <(String, List<String>)>[for (final (g, _, p) in shelves) (g, [for (final (_, l) in p) ...l])];

/// Groups that had another name before.
const groupNow = {'School': 'School and office', 'Medicine chest': 'Medicines', 'Tools and garden': 'Tools', 'Milk, cheese and eggs': 'Milk and eggs'};

/// Kinds of shops and the groups of goods they have. A shop can be of several kinds; an empty list means that it could have anything.
const shopSells = <String, List<String>>{
  'Groceries': ['Vegetables', 'Fruit', 'Milk and eggs', 'Cheese', 'Bread', 'Savoury pies and tarts', 'Chicken and poultry', 'Meat', 'Ham and cold cuts', 'Fish and seafood', 'Dry food', 'Spices and sauces', 'Cakes and sweets', 'Nuts and dried fruit', 'Snacks', 'Drinks', 'Frozen', 'Fasting food', 'Cleaning', 'Kitchen things', 'Bathroom', 'Baby', 'Home and light', 'Pets'],
  'Butcher': ['Chicken and poultry', 'Meat', 'Ham and cold cuts'],
  'Bakery': ['Bread', 'Savoury pies and tarts', 'Cakes and sweets'],
  'Greengrocer': ['Vegetables', 'Fruit', 'Nuts and dried fruit'],
  'Pharmacy': ['Medicines', 'Baby', 'Bathroom'],
  'Fish shop': ['Fish and seafood'],
  'Hardware shop': ['Tools', 'Garden', 'Home and light', 'Cleaning'],
  'Clothes shop': ['Clothes'],
  'School shop': ['School and office'],
  'Another shop': [],
  'Deli': ['Ham and cold cuts', 'Cheese', 'Bread', 'Savoury pies and tarts', 'Spices and sauces'],
  'Farmers’ market': ['Vegetables', 'Fruit', 'Milk and eggs', 'Cheese', 'Bread'],
  'Sweet shop': ['Cakes and sweets'],
  'Nut and coffee roaster': ['Nuts and dried fruit', 'Drinks', 'Snacks'],
  'Household shop': ['Kitchen things', 'Cleaning', 'Home and light', 'Bathroom'],
  'Garden centre': ['Garden'],
  'Pet shop': ['Pets'],
  'Electronics shop': ['Electronics'],
  'Shoe shop': [], 'Bookshop': [], 'Toy shop': [], 'Florist': [], 'Furniture shop': [], 'Sports shop': [], 'Church shop': [],
};
final shopKinds = [...shopSells.keys];

/// What a kind of shop is called now. The number of it in the lists of the families stays.
String shopKindName(String k) => k == 'Groceries' ? 'Supermarket' : k;

/// Names that changed. Old lists and older versions of the app still have the first one.
const nowCalled = {'Parmesan': 'Parmigiano Reggiano', 'Prosciutto': 'Prosciutto di Parma'};

/// Food that clearly belongs to one country: its small flag stands behind the name.
const flags = {
  'Quiche Lorraine': 'fr', 'Tarte Tatin': 'fr', 'Tourtière': 'ca', 'Butter tarts': 'ca', 'Sugar pie': 'ca',
  'Parmigiano Reggiano': 'it', 'Prosciutto di Parma': 'it', 'Mozzarella': 'it', 'Burrata': 'it', 'Mascarpone': 'it', 'Ricotta': 'it', 'Pecorino': 'it', 'Gorgonzola': 'it', 'Ciabatta': 'it', 'Focaccia': 'it', 'Gnocchi': 'it', 'Risotto rice': 'it', 'Pesto': 'it', 'Balsamic vinegar': 'it',
  'Bresaola': 'it', 'Mortadella': 'it', 'Pancetta': 'it', 'Coppa': 'it', 'Panettone': 'it',
  'Manchego': 'es', 'Serrano ham': 'es', 'Chorizo': 'es', 'Paella rice': 'es', 'Smoked paprika': 'es', 'Sherry vinegar': 'es', 'Piquillo peppers': 'es', 'Gazpacho': 'es', 'Churros': 'es',
  'Corn tortillas': 'mx', 'Masa flour': 'mx', 'Tomatillos': 'mx', 'Jalapeños': 'mx', 'Guacamole': 'mx', 'Chipotle': 'mx', 'Queso fresco': 'mx', 'Mole sauce': 'mx', 'Tostadas': 'mx', 'Achiote': 'mx',
  'Chimichurri': 'ar', 'Aji amarillo': 'pe', 'Halloumi': 'cy', 'Feta': 'gr', 'Nabulsi cheese': 'ps', 'Maftoul': 'ps', 'Taboun bread': 'ps', 'Musakhan spice': 'ps', 'Jameed': 'jo', 'Awarma': 'lb', 'Makanek': 'lb', 'Moghrabieh': 'lb', 'Aleppo pepper': 'sy',
  'Grana Padano': 'it', 'Italian sausage': 'it', 'Cannoli': 'it', 'Tiramisu': 'it', 'Panna cotta': 'it', 'Tomato passata': 'it', 'Bottarga': 'it', 'Crème brûlée': 'fr', 'Crème caramel': 'fr', 'Profiteroles': 'fr', 'Éclairs': 'fr', 'Gruyère': 'ch', 'Emmenthal': 'ch',
  'Pita': 'lb', 'Egyptian bread': 'eg', 'Sangak': 'ir', 'Barbari': 'ir', 'Roghni naan': 'pk', 'Sushi': 'jp', 'Sashimi': 'jp', 'Ceviche': 'pe', 'Taramasalata': 'gr', 'Gravlax': 'se',
  'Cheddar': 'gb', 'Gouda': 'nl', 'Brie': 'fr', 'Baguette': 'fr',
};

/// All other places by category, with names to tap.
const placeGroups = <(String, String, List<String>)>[
  ('eat', 'Eating out', ['Restaurant', 'Café', 'Takeout', 'Pizzeria', 'Fast food', 'Bakery café', 'Ice cream parlour', 'Shawarma and falafel', 'Food court']),
  ('office', 'Money and offices', ['Bank', 'Post office', 'Town hall', 'Tax office', 'Insurance', 'Lawyer', 'Embassy']),
  ('work', 'Work', ['Office', 'Meeting', 'Business trip', 'Training', 'Job interview']),
  ('service', 'Services', ['Haircut', 'Dry cleaner', 'Tailor', 'Shoe repair', 'Phone shop', 'Parcel point', 'Recycling', 'Vet']),
  ('car', 'Car and travel', ['Petrol station', 'Garage', 'Car wash', 'Parking', 'Airport', 'Train station', 'Bus station']),
  ('health', 'Health', ['Doctor', 'Dentist', 'Children’s doctor', 'Eye doctor', 'Hospital', 'Emergency', 'Laboratory', 'Physiotherapist', 'Optician']),
  ('church', 'Church', ['Our church', 'Monastery']),
  ('school', 'School and lessons', ['School', 'Nursery', 'Tutor', 'Music lesson', 'Library', 'Scouts']),
  ('sport', 'Sports', ['Football', 'Swimming', 'Tennis', 'Basketball', 'Gym', 'Karate', 'Gymnastics', 'Dance', 'Running', 'Judo', 'Taekwondo', 'Martial arts', 'Squash', 'Padel', 'Table tennis', 'Volleyball', 'Handball', 'Athletics', 'Cycling', 'Horse riding', 'Climbing', 'Scuba diving', 'Rowing', 'Sailing', 'Fishing', 'Hiking', 'Skiing', 'Skating', 'Chess club']),
  ('family', 'Family and friends', ['Grandparents', 'Godparents', 'Cousins', 'Friends', 'Birthday party']),
  ('free', 'Free time', ['Park', 'Playground', 'Beach', 'Pool', 'Cinema', 'Museum', 'Zoo', 'Hotel']),
];

/// Names that earlier versions offered. Families may still have them.
const olderNames = ['Supermarket', 'Water bill', 'Electricity bill', 'Internet bill', 'Rent'];
const bills = ['Water bill', 'Electricity bill', 'Internet bill', 'Rent'];

const morning = ['Make your bed', 'Get dressed', 'Brush your teeth', 'Wash your face', 'Comb your hair', 'Eat breakfast', 'Put your pyjamas away'];
const evening = ['Brush your teeth', 'Have a shower', 'Lay out clothes for tomorrow', 'Pack the school bag', 'Tidy your room', 'Read a book'];
const chores = ['Set the table', 'Clear the table', 'Wash the dishes', 'Empty the dishwasher', 'Take out the rubbish', 'Tidy your toys', 'Sweep the floor', 'Vacuum', 'Fold the laundry', 'Water the plants', 'Feed the pet', 'Help with cooking', 'Help your brother or sister'];
const bag = ['Lunch box', 'Water bottle', 'Books', 'Pencil case', 'Sports shoes', 'Sports clothes', 'Homework folder', 'Swimming things', 'Music instrument', 'Library book'];
const subjects = ['Maths', 'Reading', 'Writing', 'Spelling', 'English', 'Science', 'History', 'Geography', 'Languages', 'Art', 'Project'];
const homeNeeds = ['Tap drips', 'Light does not work', 'Change a light bulb', 'Call the plumber', 'Clean the filter', 'Clean the windows', 'Clean the fridge', 'Cut the grass', 'Car service'];
const deeds = ['Help your brother or sister', 'Share your toys', 'Call grandma', 'Help without being asked', 'Say sorry', 'Comfort someone', 'Visit someone who is ill', 'Give something away'];
const churchDeeds = ['Pray for someone', 'Light a candle for someone'];
const praises = ['Well done', 'Bravo', 'Excellent work'];
const places = ['Doctor', 'Dentist', 'Visit', 'Haircut', 'School', 'Parents’ evening', 'Football', 'Swimming', 'Music lesson', 'Bank'];
const churchPlaces = ['Divine Liturgy', 'Vespers', 'Sunday school', 'Confession', 'Baptism', 'Memorial service'];

/// Only to choose a picture for own things.
const extraPictures = ['Gift', 'Flowers', 'Key', 'Clock', 'Camera', 'Computer', 'Television', 'Bicycle', 'Bus', 'Train', 'Boat', 'Aeroplane', 'Suitcase', 'Tent', 'Bucket', 'Plug', 'Chair', 'Sofa', 'Mirror', 'Letter', 'Parcel', 'Tree', 'Sun', 'Snow', 'Pan', 'Bowl', 'Salad', 'Soup', 'Sandwich', 'Burger', 'Jar', 'Rabbit', 'Bird', 'Horse', 'Guitar', 'Piano', 'Drum', 'Basketball', 'Tennis', 'Glasses', 'Ring', 'Handbag', 'Ladder', 'Puzzle', 'Balloon'];

/// Other names of the same thing. Names that could mean several things are left out on purpose.
const alsoCalled = <String, List<String>>{
  'Spinach pie': ['Spanakopita'], 'Cheese pie': ['Tiropita'], 'Chicken pie': ['Chicken pot pie', 'Pot pie'], 'Shepherd’s pie': ["Shepherd's pie", 'Cottage pie', 'Pâté chinois'], 'Tourtière': ['Tourtiere'], 'Za’atar manakish': ["Za'atar manakish", 'Zaatar manakish', 'Manakish', 'Manouche', 'Man’oushe', 'Manousheh'], 'Lahm bi ajeen': ['Lahmajoun', 'Lahmacun', 'Sfiha'], 'Spinach fatayer': ['Fatayer'], 'Cheese rolls': ['Rakakat', 'Rakakat jibneh'], 'Sambousek': ['Sambusak'], 'Mini fruit tarts': ['Fruit tartlets', 'Tartlets'],
  'Hummus': ['Hommos', 'Houmous', 'Homos'], 'Baba ganoush': ['Baba ghanoush', 'Babaganoush', 'Baba ghannouj'], 'Mutabbal': ['Moutabal', 'Mtabbal'], 'Toum': ['Garlic sauce', 'Garlic paste'], 'Tabbouleh': ['Tabouleh', 'Taboule'], 'Fattoush': ['Fattouche'],
  'Koussa': ['Kousa', 'Cousa', 'White zucchini'], 'Sirloin steak': ['Contre-filet', 'Contrefilet', 'Striploin', 'New York steak'], 'Coppa': ['Capocollo', 'Capicola', 'Capicollo'], 'Soy sauce': ['Soya sauce'], 'Emmenthal': ['Swiss cheese', 'Emmental'], 'Gruyère': ['Gruyere'], 'Kibbeh nayyeh': ['Raw kibbeh', 'Kibbeh nayeh'],
  'Red caviar': ['Salmon roe', 'Ikura'], 'Black caviar': ['Caviar', 'Sturgeon caviar'], 'Beef tartare': ['Steak tartare', 'Tartare', 'Tartar'], 'Taramasalata': ['Tarama'], 'Fish fingers': ['Fish sticks'], 'Gravlax': ['Gravadlax'],
  'Egyptian bread': ['Aish baladi', 'Baladi bread'], 'Roti': ['Chapati', 'Chapatti'], 'Sangak': ['Sangak bread'], 'Barbari': ['Barbari bread'], 'Lavash': ['Lavash bread'], 'Naan': ['Nan'],
  'Crème brûlée': ['Creme brulee', 'Crème brulée'], 'Crème caramel': ['Creme caramel', 'Flan'], 'Éclairs': ['Eclairs'], 'Namoura': ['Nammoura', 'Basbousa', 'Harissa cake'], 'Kunafa': ['Knafeh', 'Kanafeh', 'Knefeh'], 'Maamoul': ["Ma'amoul"], 'Qatayef': ['Atayef', 'Katayef'], 'Awameh': ['Luqaimat', 'Lokma'], 'Ghraybeh': ['Ghorayeba', 'Ghraibeh'], 'Muhallabia': ['Mouhalabieh', 'Mahalabia', 'Milk pudding'], 'Rice pudding': ['Riz bi haleeb'], 'Znoud el-sit': ['Znoud el sett'], 'Turkish delight': ['Malban', 'Raha'], 'Sesame brittle': ['Simsimiyeh'], 'Pistachio brittle': ['Fustokiyeh'],
  'Flax seeds': ['Linseed', 'Flaxseed'], 'Hemp seeds': ['Hemp hearts'], 'Tinned chickpeas': ['Canned chickpeas'], 'Orange marmalade': ['Marmalade'], 'Date molasses': ['Date syrup', 'Dibs'], 'Chipotle': ['Chipotle peppers'],
  'Hat': ['Sun hat'], 'Toque': ['Tuque', 'Beanie', 'Winter hat'], 'Phone': ['Cell phone', 'Mobile phone', 'Smartphone'], 'Charging cable': ['Charger cable'], 'USB-C to USB-C cable': ['USB-C cable', 'USB c to c', 'Type C cable'], 'USB stick': ['USB key', 'Flash drive', 'Thumb drive'], 'External hard drive': ['Hard drive', 'SSD'], 'TV': ['Television set'], 'Network cable': ['Ethernet cable', 'LAN cable'], 'Router': ['Modem'], 'Card sleeve': ['RFID sleeve'], 'Faraday bag': ['Signal blocking bag'], 'Faraday box': ['Signal blocking box'], 'Mouse': ['Computer mouse'], 'Power bar': ['Power strip'], 'Coffee maker': ['Coffee machine'],
  'Jibneh arabieh': ['Arabic cheese', 'Jibneh'], 'Majdouleh': ['Braided cheese', 'Majdoule'], 'Baladi cheese': ['Jibneh baladieh', 'Balady cheese'], 'Areesh': ['Arish cheese', 'Areesheh'], 'Nabulsi cheese': ['Nabulsi', 'Jibneh nabulsieh'], 'Akkawi': ['Akkawi cheese', 'Ackawi'], 'Shanklish': ['Shankleesh', 'Chanklich'],
  'Secateurs': ['Pruning shears', 'Garden scissors'], 'Spade': ['Shovel'], 'Torch': ['Flashlight'], 'Spirit level': ['Level', 'Water level'], 'Utility knife': ['Box cutter', 'Stanley knife'], 'Tie': ['Necktie'], 'Trainers': ['Sneakers'], 'Jumper': ['Sweater', 'Pullover'], 'Jacket': ['Blazer'],
  'Pain and fever relief': ['Painkillers', 'Headache tablets'], 'Throat lozenges': ['Cough drops'], 'Nose spray': ['Nasal spray'], 'Saline': ['Saline solution', 'Salt water spray'], 'Prescription to collect': ['Prescription'], 'Allergy tablets': ['Antihistamine', 'Hay fever tablets'], 'Insect bite cream': ['Mosquito bite cream'], 'Barbecue charcoal': ['Charcoal', 'Coal'],
  'Beef fillet': ['Fillet', 'Beef tenderloin', 'Tenderloin'], 'Filet mignon': ['Filet mignon medallions'], 'Minced beef': ['Ground beef', 'Beef mince'], 'Minced chicken': ['Chicken mince', 'Ground chicken'], 'Minced lamb': ['Ground lamb', 'Lamb mince'],
  'Molokhia': ['Mloukhieh', 'Mulukhiyah', 'Molokheya', 'Jute leaves'], 'Kafta': ['Kofta', 'Kefta'], 'Kibbeh': ['Kibbe', 'Kubbeh'], 'Custard apple': ['Ishta fruit', 'Ishtah', 'Butter apple', 'Sugar apple', 'Cherimoya'], 'Ashta': ['Clotted cream', 'Kashta'], 'Prickly pears': ['Cactus fruit', 'Cactus pear', 'Sabr', 'Sabbar'], 'Dragon fruit': ['Pitaya'], 'Passion fruit': ['Maracuja'],
  'Jameed': ['Dried yoghurt', 'Dried yogurt'], 'Freekeh': ['Frikeh', 'Farik'], 'Maftoul': ['Palestinian couscous'], 'Moghrabieh': ['Lebanese couscous', 'Pearl couscous'], 'Ka’ak': ["Ka'ak", 'Kaak'], 'Vine leaves': ['Grape leaves'], 'Saj bread': ['Saj', 'Shrak'], 'Orange blossom water': ['Orange flower water'], 'Makdous': ['Stuffed aubergines in oil'], 'Seven spices': ['Baharat'], 'Arabic coffee': ['Turkish coffee'], 'Shish tawook': ['Shish taouk'],
  'Risotto rice': ['Arborio rice', 'Carnaroli rice'], 'Tomato passata': ['Passata', 'Tomato sauce', 'Passata di pomodoro'], 'Lasagne sheets': ['Lasagne', 'Lasagna'], 'Masa flour': ['Masa harina'], 'Yuca': ['Cassava', 'Manioc'], 'Plantains': ['Cooking bananas'], 'Jalapeños': ['Jalapenos'], 'Yerba mate': ['Mate tea'], 'Arepa flour': ['Masarepa'], 'Smoked paprika': ['Pimentón'], 'Lupin beans': ['Turmus'],
  'Prosciutto di Parma': ['Prosciutto', 'Parma ham', 'Prosciutto crudo'], 'Parmigiano Reggiano': ['Parmesan', 'Parmesan cheese', 'Parmigiano'], 'Turkey slices': ['Sliced turkey'], 'Serrano ham': ['Jamón', 'Jamón serrano', 'Jamon', 'Jamon serrano'], 'Basturma': ['Pastirma', 'Pastourma'], 'Sujuk': ['Soujouk', 'Sucuk'], 'Mortadella': ['Bologna'], 'Hot dogs': ['Frankfurters'], 'Smoked salmon': ['Lox'],
  'Tuna': ['Tinned tuna', 'Canned tuna', 'Tuna in a tin'], 'Sardines': ['Tinned sardines', 'Canned sardines'], 'Brazil nuts': ['Brazilian nuts'], 'Nuts': ['Mixed nuts'], 'Cashews': ['Cashew nuts', 'Cashew'], 'Macadamia nuts': ['Macadamias'], 'Pine nuts': ['Pignoli'], 'Prunes': ['Dried plums'],
  'Chicken drumsticks': ['Drumsticks'], 'Shrimps': ['Prawns', 'Shrimp'], 'Frozen prawns': ['Frozen shrimps'], 'Squid': ['Calamari'], 'Grouper': ['Hamour', 'Hammour', 'هامور'],
  'Aubergines': ['Eggplant', 'Eggplants'], 'Courgettes': ['Zucchini'], 'Peppers': ['Bell peppers', 'Capsicum'], 'Fresh coriander': ['Cilantro', 'Coriander leaves'], 'Green onions': ['Scallions', 'Spring onions'], 'Rocket': ['Arugula'],
  'Beetroot': ['Beets'], 'Sweetcorn': ['Corn'], 'Chillies': ['Chili peppers', 'Chilies'], 'Mandarins': ['Tangerines', 'Clementines'], 'Radishes': ['Radish'], 'Okra': ['Bamia', 'Bamieh'],
  'Yoghurt': ['Yogurt'], 'Greek yoghurt': ['Greek yogurt'], 'Plant yoghurt': ['Plant yogurt'], 'Halloumi': ['Haloumi', 'Hallumi'], 'Labneh': ['Labne'], 'Plant milk': ['Vegan milk'],
  'Flat bread': ['Flatbread', 'Markouk', 'Marqouk', 'Marqouq', 'Markook'], 'Pita': ['Pita bread', 'Arabic bread', 'Khobz'], 'Wholemeal bread': ['Whole wheat bread', 'Sliced wholemeal bread'], 'Rolls': ['Bread rolls'], 'Toast bread': ['Sliced bread'],
  'Tinned tomatoes': ['Canned tomatoes'], 'Biscuits': ['Cookies'], 'Breakfast cereal': ['Cereal', 'Cornflakes'], 'Za’atar': ["Za'atar", 'Zaatar', 'Zaatar mix'], 'Cornflour': ['Cornstarch'], 'Icing sugar': ['Powdered sugar'], 'Oats': ['Oatmeal', 'Porridge oats'],
  'Chickpeas': ['Garbanzo beans'], 'Fava beans': ['Broad beans', 'Ful'], 'Stuffed vine leaves': ['Dolma', 'Dolmades', 'Warak enab'], 'Chips': ['French fries', 'Fries'], 'Crisps': ['Potato crisps', 'Potato chips'], 'Filo pastry': ['Phyllo', 'Filo'],
  'Stock': ['Stock cubes', 'Broth', 'Bouillon'], 'Spices': ['Seasoning'], 'Chilli flakes': ['Chili flakes'],
  'Washing-up liquid': ['Dish soap'], 'Washing powder': ['Laundry powder', 'Detergent'], 'Laundry liquid': ['Liquid detergent'], 'Bin bags': ['Trash bags', 'Garbage bags', 'Rubbish bags'], 'Paper towels': ['Kitchen roll'], 'Foil': ['Aluminium foil', 'Aluminum foil'], 'Cling film': ['Plastic wrap'], 'Baking paper': ['Parchment paper'],
  'Nappies': ['Diapers'], 'Nappy cream': ['Diaper cream'], 'Baby wipes': ['Wet wipes'], 'Plasters': ['Adhesive bandages', 'Band aids'], 'Moisturiser': ['Moisturizer', 'Body lotion'], 'Hand sanitiser': ['Hand sanitizer'], 'Tissues': ['Kleenex'],
  'Eraser': ['Rubber'], 'Colouring pencils': ['Colored pencils', 'Crayons'], 'Sticky tape': ['Tape', 'Sellotape'], 'Cat litter': ['Litter'], 'Batteries': ['Battery'],
};
