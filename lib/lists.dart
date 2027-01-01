// Ready-made things to tap, so that nobody has to type much.

const goods = <(String, List<String>)>[
  ('Chicken and poultry', ['Whole chicken', 'Boneless chicken', 'Chicken breast', 'Chicken legs', 'Chicken thighs', 'Chicken wings', 'Minced chicken', 'Turkey', 'Duck']),
  ('Meat', ['Minced beef', 'Steak', 'Sirloin steak', 'Beef fillet', 'Rib-eye steak', 'Stewing beef', 'Beef roast', 'Bone marrow', 'Veal', 'Lamb chops', 'Leg of lamb', 'Lamb shoulder', 'Minced lamb', 'Kafta', 'Kibbeh', 'Pork chops', 'Sausages']),
  ('Ham and cold cuts', ['Prosciutto', 'Ham', 'Salami', 'Mortadella', 'Turkey slices', 'Pastrami', 'Pepperoni', 'Chorizo', 'Bresaola', 'Bacon', 'Cold cuts']),
  ('Fish and seafood', ['White fish', 'Salmon', 'Smoked salmon', 'Tuna', 'Sardines', 'Shrimps', 'Squid', 'Octopus', 'Mussels']),
  ('Vegetables', ['Potatoes', 'Tomatoes', 'Cucumbers', 'Onions', 'Garlic', 'Carrots', 'Lettuce', 'Spinach', 'Peppers', 'Aubergines', 'Courgettes', 'Broccoli', 'Cauliflower', 'Cabbage', 'Mushrooms', 'Okra', 'Molokhia', 'Parsley', 'Mint']),
  ('Fruit', ['Apples', 'Bananas', 'Oranges', 'Lemons', 'Grapes', 'Pears', 'Strawberries', 'Watermelon', 'Avocados', 'Dates', 'Pomegranate', 'Passion fruit', 'Dragon fruit', 'Custard apple', 'Prickly pears']),
  ('Bread', ['Bread', 'Flat bread', 'Pita', 'Toast bread', 'Wholemeal bread', 'Rolls', 'Rusks', 'Burger buns']),
  ('Cakes and sweets', ['Cake', 'Chocolate cake', 'Cheesecake', 'Birthday cake', 'Carrot cake', 'Cupcakes', 'Doughnuts', 'Croissants', 'Pie', 'Baklava', 'Biscuits', 'Chocolate', 'Candy', 'Ice cream']),
  ('Milk, cheese and eggs', ['Milk', 'Eggs', 'Butter', 'Yoghurt', 'Cheese', 'White cheese', 'Cream', 'Labneh']),
  ('Dry food', ['Rice', 'Pasta', 'Flour', 'Sugar', 'Oats', 'Breakfast cereal', 'Tinned tomatoes', 'Honey', 'Jam']),
  ('Spices and sauces', ['Salt', 'Black pepper', 'Spices', 'Olive oil', 'Oil', 'Vinegar', 'Tomato paste', 'Ketchup', 'Mayonnaise', 'Mustard', 'Stock', 'Pickles']),
  ('Lebanese and Arab kitchen', ['Freekeh', 'Maftoul', 'Moghrabieh', 'Jameed', 'Kishk', 'Za’atar', 'Sumac', 'Pomegranate molasses', 'Vine leaves', 'Makdous', 'Pickled turnips', 'Saj bread', 'Ka’ak', 'Nabulsi cheese', 'Akkawi', 'Orange blossom water', 'Rose water', 'Arabic coffee']),
  ('Italian kitchen', ['Spaghetti', 'Penne', 'Lasagne sheets', 'Gnocchi', 'Risotto rice', 'Tomato passata', 'Pesto', 'Balsamic vinegar', 'Sun-dried tomatoes', 'Mozzarella', 'Parmesan', 'Mascarpone', 'Burrata', 'Ciabatta', 'Focaccia', 'Breadsticks']),
  ('Spanish and Latin kitchen', ['Paella rice', 'Smoked paprika', 'Sherry vinegar', 'Manchego', 'Corn tortillas', 'Masa flour', 'Jalapeños', 'Salsa', 'Guacamole', 'Pinto beans', 'Plantains', 'Yuca', 'Tomatillos', 'Chimichurri', 'Dulce de leche', 'Yerba mate']),
  ('Fasting food', ['Lentils', 'Chickpeas', 'Beans', 'Bulgur', 'Tahini', 'Halva', 'Olives', 'Hummus', 'Plant milk', 'Tofu']),
  ('Nuts and dried fruit', ['Nuts', 'Almonds', 'Pistachios', 'Cashews', 'Walnuts', 'Brazil nuts', 'Hazelnuts', 'Peanuts', 'Pecans', 'Macadamia nuts', 'Pine nuts', 'Raisins', 'Dried apricots']),
  ('Snacks', ['Crisps', 'Popcorn', 'Crackers']),
  ('Drinks', ['Water', 'Juice', 'Coffee', 'Tea', 'Sparkling water', 'Wine']),
  ('Frozen', ['Frozen vegetables', 'Chips', 'Pizza', 'Pastry sheets']),
  ('Cleaning', ['Washing powder', 'Washing-up liquid', 'Dishwasher tablets', 'Bin bags', 'Sponges', 'Bleach']),
  ('Kitchen things', ['Paper towels', 'Foil', 'Baking paper', 'Cling film', 'Freezer bags', 'Food containers', 'Napkins']),
  ('Bathroom', ['Toilet paper', 'Soap', 'Shampoo', 'Toothpaste', 'Toothbrushes', 'Tissues', 'Shower gel', 'Deodorant']),
  ('Baby', ['Nappies', 'Baby wipes', 'Baby food']),
  ('Medicine chest', ['Plasters', 'Vitamins', 'Thermometer']),
  ('School', ['Notebooks', 'Pencils', 'Pens', 'Glue stick', 'Eraser', 'Colouring pencils', 'Paper', 'Scissors', 'Ruler']),
  ('Clothes', ['Socks', 'Underwear', 'T-shirts', 'Trousers', 'Pyjamas', 'Shoes', 'Coat', 'Hat', 'Scarf']),
  ('Home and light', ['Light bulbs', 'Batteries', 'Candles', 'Matches']),
  ('Tools and garden', ['Screws', 'Nails', 'Paint', 'Hammer', 'Screwdriver', 'Garden soil', 'Seeds']),
  ('Pets', ['Cat food', 'Dog food', 'Cat litter', 'Pet treats']),
];

/// Kinds of shops and the groups of goods they have. A shop can be of several kinds.
const shopSells = <String, List<String>>{
  'Groceries': ['Chicken and poultry', 'Meat', 'Ham and cold cuts', 'Fish and seafood', 'Vegetables', 'Fruit', 'Bread', 'Cakes and sweets', 'Milk, cheese and eggs', 'Dry food', 'Spices and sauces', 'Lebanese and Arab kitchen', 'Italian kitchen', 'Spanish and Latin kitchen', 'Fasting food', 'Nuts and dried fruit', 'Snacks', 'Drinks', 'Frozen', 'Cleaning', 'Kitchen things', 'Bathroom', 'Baby', 'Home and light', 'Pets'],
  'Butcher': ['Chicken and poultry', 'Meat', 'Ham and cold cuts'],
  'Bakery': ['Bread', 'Cakes and sweets'],
  'Greengrocer': ['Vegetables', 'Fruit', 'Nuts and dried fruit'],
  'Fish shop': ['Fish and seafood'],
  'Pharmacy': ['Medicine chest', 'Baby', 'Bathroom'],
  'Hardware shop': ['Tools and garden', 'Home and light', 'Cleaning'],
  'School shop': ['School'],
  'Clothes shop': ['Clothes'],
  'Pet shop': ['Pets'],
  'Another shop': [],
};
final shopKinds = [...shopSells.keys];

/// All other places by category, with names to tap.
const placeGroups = <(String, String, List<String>)>[
  ('office', 'Money and offices', ['Bank', 'Post office', 'Town hall']),
  ('health', 'Health', ['Doctor', 'Dentist', 'Hospital', 'Optician']),
  ('church', 'Church', ['Our church', 'Monastery']),
  ('school', 'School and lessons', ['School', 'Nursery', 'Football', 'Swimming', 'Music lesson']),
  ('family', 'Family and friends', ['Grandparents', 'Godparents', 'Cousins', 'Friends']),
  ('free', 'Free time', ['Park', 'Library', 'Playground', 'Restaurant', 'Haircut']),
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
const places = ['Doctor', 'Dentist', 'School', 'Parents’ evening', 'Football', 'Swimming', 'Music lesson', 'Visit', 'Bank', 'Haircut'];
const churchPlaces = ['Divine Liturgy', 'Vespers', 'Sunday school', 'Confession', 'Baptism', 'Memorial service'];

/// Only to choose a picture for own things.
const extraPictures = ['Gift', 'Flowers', 'Umbrella', 'Key', 'Clock', 'Camera', 'Computer', 'Television', 'Bicycle', 'Bus', 'Train', 'Boat', 'Aeroplane', 'Suitcase', 'Tent', 'Bucket', 'Plug', 'Chair', 'Sofa', 'Mirror', 'Letter', 'Parcel', 'Tree', 'Sun', 'Snow', 'Pan', 'Bowl', 'Salad', 'Soup', 'Sandwich', 'Burger', 'Jar', 'Rabbit', 'Bird', 'Horse', 'Guitar', 'Piano', 'Drum', 'Basketball', 'Tennis', 'Glasses', 'Ring', 'Handbag', 'Ladder', 'Puzzle', 'Balloon'];

/// Found by typing. Not shown as buttons, so the lists stay short.
const moreGoods = <(String, List<String>)>[
  ('Vegetables', ['Fresh coriander', 'Dill', 'Basil', 'Rosemary', 'Thyme', 'Oregano', 'Sage', 'Chives', 'Bay leaves', 'Curry leaves', 'Lemongrass',
    'Green onions', 'Leeks', 'Celery', 'Ginger', 'Radishes', 'Beetroot', 'Sweet potatoes', 'Pumpkin', 'Green beans', 'Peas', 'Asparagus', 'Artichokes', 'Rocket', 'Kale', 'Chillies', 'Sweetcorn']),
  ('Fruit', ['Limes', 'Mandarins', 'Grapefruit', 'Blueberries', 'Raspberries', 'Mangoes', 'Pineapple', 'Papaya', 'Kiwi', 'Peaches', 'Plums', 'Cherries', 'Figs', 'Melon', 'Coconut', 'Guavas', 'Lychees', 'Persimmons', 'Loquats', 'Quinces', 'Green almonds', 'Starfruit']),
  ('Milk, cheese and eggs', ['Halloumi', 'Feta', 'Cheddar', 'Gouda', 'Brie', 'Ricotta', 'Cream cheese', 'Cottage cheese', 'Paneer', 'Kashkaval', 'Shanklish', 'Ashta',
    'Greek yoghurt', 'Laban', 'Kefir', 'Sour cream', 'Whipping cream', 'Ghee', 'Condensed milk', 'Evaporated milk']),
  ('Fish and seafood', ['Grouper', 'Sea bass', 'Sea bream', 'Cod', 'Haddock', 'Trout', 'Snapper', 'Tilapia', 'Mackerel', 'Halibut', 'Kingfish', 'Crab', 'Lobster', 'Scallops', 'Clams', 'Oysters', 'Anchovies', 'Tuna steak', 'Fresh sardines', 'Herring', 'Smoked trout', 'Smoked mackerel', 'Tinned salmon', 'Crab sticks', 'Fish roe']),
  ('Meat', ['Filet mignon', 'Brisket', 'Short ribs', 'Beef strips', 'Beef cubes', 'Burgers', 'Liver', 'Lamb shanks', 'Lamb cubes', 'Rack of lamb']),
  ('Lebanese and Arab kitchen', ['Dried molokhia', 'Seven spices', 'Dried mint', 'Dried limes', 'Mahlab', 'Mastic', 'Red pepper paste', 'Aleppo pepper', 'Grape molasses', 'Carob molasses', 'Vermicelli', 'Taboun bread', 'Labneh balls', 'Dukkah', 'Tamarind', 'Jallab', 'Awarma', 'Musakhan spice', 'Maqluba spice', 'Lupin beans']),
  ('Italian kitchen', ['Tagliatelle', 'Fusilli', 'Farfalle', 'Ravioli', 'Tortellini', 'Orzo', 'Bucatini', 'Pecorino', 'Gorgonzola', 'Porcini mushrooms', 'Cannellini beans', 'Truffle oil', 'Semolina', 'Pizza dough', 'Ladyfingers', 'Panettone', 'Espresso']),
  ('Spanish and Latin kitchen', ['Piquillo peppers', 'Gazpacho', 'Chipotle', 'Arepa flour', 'Queso fresco', 'Hominy', 'Achiote', 'Aji amarillo', 'Mole sauce', 'Empanada dough', 'Tostadas', 'Taco shells', 'Refried beans', 'Guava paste', 'Dried chillies', 'Churros']),
  ('Meat', ['Shawarma meat', 'Makanek']),
  ('Chicken and poultry', ['Shish tawook']),
  ('Chicken and poultry', ['Chicken drumsticks', 'Chicken tenders', 'Turkey breast', 'Quail']),
  ('Bread', ['Sourdough', 'Baguette', 'Tortillas', 'Naan', 'Bagels', 'Breadcrumbs', 'Wraps', 'Rye bread']),
  ('Dry food', ['Basmati rice', 'Jasmine rice', 'Brown rice', 'Quinoa', 'Couscous', 'Barley', 'Polenta', 'Red lentils', 'Green lentils', 'Black beans', 'Kidney beans', 'Fava beans', 'Split peas',
        'Baking powder', 'Baking soda', 'Yeast', 'Cornflour', 'Icing sugar', 'Cocoa', 'Molasses']),
  ('Dry food', ['Peanut butter', 'Maple syrup']),
  ('Spices and sauces', ['Coriander seeds', 'Ground coriander', 'Cumin', 'Turmeric', 'Paprika', 'Cinnamon', 'Cardamom', 'Cloves', 'Nutmeg', 'Saffron', 'Vanilla', 'Chilli flakes', 'Soy sauce', 'Hot sauce', 'Capers', 'Coconut oil', 'Sesame oil']),
  ('Ham and cold cuts', ['Pancetta', 'Speck', 'Serrano ham', 'Coppa', 'Smoked turkey', 'Roast beef slices', 'Corned beef', 'Basturma', 'Sujuk', 'Hot dogs', 'Pâté']),
  ('Nuts and dried fruit', ['Chestnuts', 'Sunflower seeds', 'Pumpkin seeds', 'Sesame seeds', 'Chia seeds', 'Mixed seeds', 'Dried figs', 'Prunes', 'Dried cranberries']),
  ('Snacks', ['Granola bars']),
  ('Cakes and sweets', ['Sponge cake', 'Fruit cake', 'Muffins', 'Brownies', 'Tart', 'Apple pie', 'Waffles', 'Pancakes', 'Macarons', 'Gingerbread', 'Dark chocolate', 'Lollipops', 'Chewing gum', 'Marshmallows', 'Marzipan', 'Pudding', 'Jelly', 'Ice lollies', 'Kunafa', 'Maamoul', 'Turkish delight', 'Cake candles']),
  ('Clothes', ['School uniform', 'Belt', 'Tights', 'Jumper', 'Dress', 'Skirt', 'Shirt', 'Swimsuit', 'Winter gloves']),
  ('Tools and garden', ['Tape measure', 'Spanner', 'Sandpaper', 'Wall plugs', 'Rope', 'Plants', 'Flower pots', 'Watering can']),
  ('Kitchen things', ['Paper plates', 'Paper cups', 'Straws']),
  ('Fasting food', ['Oat milk', 'Soy milk', 'Almond milk', 'Coconut milk', 'Falafel', 'Baba ganoush', 'Stuffed vine leaves', 'Lentil soup', 'Edamame', 'Nut butter', 'Tempeh', 'Plant yoghurt', 'Nut bars']),
  ('Drinks', ['Herbal tea', 'Sparkling juice', 'Decaf coffee']),
  ('Frozen', ['Frozen peas', 'Frozen berries', 'Frozen spinach', 'Frozen fish fillets', 'Frozen prawns', 'Dumplings', 'Puff pastry', 'Filo pastry']),
  ('Cleaning', ['Laundry liquid', 'Stain remover', 'Fabric softener', 'Surface cleaner', 'Glass cleaner', 'Toilet cleaner', 'Mop refills', 'Gloves', 'Recycling bags']),
  ('Bathroom', ['Conditioner', 'Floss', 'Mouthwash', 'Razors', 'Shaving cream', 'Hand wash', 'Cotton pads', 'Sanitary pads', 'Tampons', 'Moisturiser', 'Sunscreen', 'Lip balm', 'Hand sanitiser']),
  ('Baby', ['Nappy cream', 'Changing mats', 'Bibs', 'Bottle brushes', 'Baby shampoo']),
  ('Medicine chest', ['Gauze', 'Bandages', 'Medical tape', 'Saline', 'Instant cold packs']),
  ('School', ['Highlighters', 'Markers', 'Sharpener', 'Folders', 'Sticky tape', 'Stapler', 'Staples', 'Printer ink', 'Lunch bags', 'Envelopes']),
  ('Home and light', ['Extension lead', 'Hooks', 'Filters']),
  ('Pets', ['Waste bags', 'Birdseed', 'Pet shampoo']),
];

/// Other names of the same thing. Names that could mean several things are left out on purpose.
const alsoCalled = <String, List<String>>{
  'Beef fillet': ['Fillet', 'Beef tenderloin', 'Tenderloin'], 'Filet mignon': ['Filet mignon medallions'], 'Minced beef': ['Ground beef', 'Beef mince'], 'Minced chicken': ['Chicken mince', 'Ground chicken'], 'Minced lamb': ['Ground lamb', 'Lamb mince'],
  'Molokhia': ['Mloukhieh', 'Mulukhiyah', 'Molokheya', 'Jute leaves'], 'Kafta': ['Kofta', 'Kefta'], 'Kibbeh': ['Kibbe', 'Kubbeh'], 'Custard apple': ['Ishta fruit', 'Ishtah', 'Butter apple', 'Sugar apple', 'Cherimoya'], 'Ashta': ['Clotted cream', 'Kashta'], 'Prickly pears': ['Cactus fruit', 'Cactus pear', 'Sabr', 'Sabbar'], 'Dragon fruit': ['Pitaya'], 'Passion fruit': ['Maracuja'],
  'Jameed': ['Dried yoghurt', 'Dried yogurt'], 'Freekeh': ['Frikeh', 'Farik'], 'Maftoul': ['Palestinian couscous'], 'Moghrabieh': ['Lebanese couscous', 'Pearl couscous'], 'Ka’ak': ["Ka'ak", 'Kaak'], 'Vine leaves': ['Grape leaves'], 'Saj bread': ['Markouk', 'Shrak'], 'Orange blossom water': ['Orange flower water'], 'Makdous': ['Stuffed aubergines in oil'], 'Seven spices': ['Baharat'], 'Arabic coffee': ['Turkish coffee'], 'Shish tawook': ['Shish taouk'],
  'Risotto rice': ['Arborio rice', 'Carnaroli rice'], 'Tomato passata': ['Passata'], 'Lasagne sheets': ['Lasagne', 'Lasagna'], 'Masa flour': ['Masa harina'], 'Yuca': ['Cassava', 'Manioc'], 'Plantains': ['Cooking bananas'], 'Jalapeños': ['Jalapenos'], 'Yerba mate': ['Mate tea'], 'Arepa flour': ['Masarepa'], 'Smoked paprika': ['Pimentón'], 'Lupin beans': ['Turmus'],
  'Prosciutto': ['Parma ham', 'Prosciutto crudo'], 'Turkey slices': ['Sliced turkey'], 'Serrano ham': ['Jamón', 'Jamón serrano'], 'Basturma': ['Pastirma', 'Pastourma'], 'Sujuk': ['Soujouk', 'Sucuk'], 'Mortadella': ['Bologna'], 'Hot dogs': ['Frankfurters'], 'Smoked salmon': ['Lox'],
  'Tuna': ['Tinned tuna', 'Canned tuna', 'Tuna in a tin'], 'Sardines': ['Tinned sardines', 'Canned sardines'], 'Brazil nuts': ['Brazilian nuts'], 'Nuts': ['Mixed nuts'], 'Cashews': ['Cashew nuts', 'Cashew'], 'Macadamia nuts': ['Macadamias'], 'Pine nuts': ['Pignoli'], 'Prunes': ['Dried plums'],
  'Chicken drumsticks': ['Drumsticks'], 'Shrimps': ['Prawns', 'Shrimp'], 'Frozen prawns': ['Frozen shrimps'], 'Squid': ['Calamari'], 'Grouper': ['Hamour', 'Hammour', 'هامور'],
  'Aubergines': ['Eggplant', 'Eggplants'], 'Courgettes': ['Zucchini'], 'Peppers': ['Bell peppers', 'Capsicum'], 'Fresh coriander': ['Cilantro', 'Coriander leaves'], 'Green onions': ['Scallions', 'Spring onions'], 'Rocket': ['Arugula'],
  'Beetroot': ['Beets'], 'Sweetcorn': ['Corn'], 'Chillies': ['Chili peppers', 'Chilies'], 'Mandarins': ['Tangerines', 'Clementines'], 'Radishes': ['Radish'], 'Okra': ['Bamia', 'Bamieh'],
  'Yoghurt': ['Yogurt'], 'Greek yoghurt': ['Greek yogurt'], 'Plant yoghurt': ['Plant yogurt'], 'Halloumi': ['Haloumi', 'Hallumi'], 'Labneh': ['Labne'], 'Plant milk': ['Vegan milk'],
  'Flat bread': ['Flatbread'], 'Pita': ['Pita bread'], 'Wholemeal bread': ['Whole wheat bread', 'Sliced wholemeal bread'], 'Rolls': ['Bread rolls'], 'Toast bread': ['Sliced bread'],
  'Tinned tomatoes': ['Canned tomatoes'], 'Biscuits': ['Cookies'], 'Breakfast cereal': ['Cereal', 'Cornflakes'], 'Za’atar': ["Za'atar", 'Zaatar', 'Zaatar mix'], 'Cornflour': ['Cornstarch'], 'Icing sugar': ['Powdered sugar'], 'Oats': ['Oatmeal', 'Porridge oats'],
  'Chickpeas': ['Garbanzo beans'], 'Fava beans': ['Broad beans', 'Ful'], 'Stuffed vine leaves': ['Dolma', 'Dolmades', 'Warak enab'], 'Chips': ['French fries', 'Fries'], 'Crisps': ['Potato crisps', 'Potato chips'], 'Filo pastry': ['Phyllo', 'Filo'],
  'Stock': ['Stock cubes', 'Broth', 'Bouillon'], 'Spices': ['Seasoning'], 'Chilli flakes': ['Chili flakes'],
  'Washing-up liquid': ['Dish soap'], 'Washing powder': ['Laundry powder', 'Detergent'], 'Laundry liquid': ['Liquid detergent'], 'Bin bags': ['Trash bags', 'Garbage bags', 'Rubbish bags'], 'Paper towels': ['Kitchen roll'], 'Foil': ['Aluminium foil', 'Aluminum foil'], 'Cling film': ['Plastic wrap'], 'Baking paper': ['Parchment paper'],
  'Nappies': ['Diapers'], 'Nappy cream': ['Diaper cream'], 'Baby wipes': ['Wet wipes'], 'Plasters': ['Adhesive bandages', 'Band aids'], 'Moisturiser': ['Moisturizer', 'Body lotion'], 'Hand sanitiser': ['Hand sanitizer'], 'Tissues': ['Kleenex'],
  'Eraser': ['Rubber'], 'Colouring pencils': ['Colored pencils', 'Crayons'], 'Sticky tape': ['Tape', 'Sellotape'], 'Cat litter': ['Litter'], 'Batteries': ['Battery'],
};
