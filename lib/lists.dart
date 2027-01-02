// Ready-made things to tap, so that nobody has to type much.

const goods = <(String, List<String>)>[
  ('Vegetables', ['Potatoes', 'Tomatoes', 'Cucumbers', 'Onions', 'Garlic', 'Carrots', 'Lettuce', 'Peppers', 'Parsley', 'Spinach', 'Aubergines', 'Courgettes', 'Broccoli', 'Cauliflower', 'Cabbage', 'Mushrooms', 'Mint', 'Okra', 'Molokhia', 'Jalapeños', 'Tomatillos', 'Yuca', 'Vine leaves']),
  ('Fruit', ['Apples', 'Bananas', 'Oranges', 'Lemons', 'Grapes', 'Pears', 'Strawberries', 'Watermelon', 'Avocados', 'Dates', 'Pomegranate', 'Passion fruit', 'Dragon fruit', 'Custard apple', 'Prickly pears', 'Plantains']),
  ('Milk and eggs', ['Milk', 'Eggs', 'Butter', 'Yoghurt', 'Labneh', 'Cream']),
  ('Cheese', ['Cheese', 'Halloumi', 'Akkawi', 'Nabulsi cheese', 'Feta', 'Shanklish', 'White cheese', 'Mozzarella', 'Parmigiano Reggiano', 'Baladi cheese', 'Majdouleh', 'String cheese', 'Areesh', 'Jibneh arabieh', 'Cheddar', 'Cream cheese', 'Mascarpone', 'Burrata', 'Manchego']),
  ('Bread', ['Bread', 'Flat bread', 'Pita', 'Toast bread', 'Wholemeal bread', 'Rolls', 'Baguette', 'Burger buns', 'Ka’ak', 'Saj bread', 'Ciabatta', 'Focaccia', 'Corn tortillas', 'Breadsticks', 'Rusks']),
  ('Chicken and poultry', ['Whole chicken', 'Boneless chicken', 'Chicken breast', 'Chicken legs', 'Chicken thighs', 'Chicken wings', 'Minced chicken', 'Turkey', 'Duck']),
  ('Meat', ['Minced beef', 'Steak', 'Beef fillet', 'Stewing beef', 'Beef roast', 'Lamb chops', 'Leg of lamb', 'Minced lamb', 'Kafta', 'Sausages', 'Sirloin steak', 'Rib-eye steak', 'Veal', 'Lamb shoulder', 'Kibbeh', 'Pork chops', 'Bone marrow']),
  ('Ham and cold cuts', ['Ham', 'Turkey slices', 'Salami', 'Mortadella', 'Prosciutto di Parma', 'Pastrami', 'Pepperoni', 'Chorizo', 'Bacon', 'Bresaola', 'Cold cuts']),
  ('Fish and seafood', ['White fish', 'Salmon', 'Smoked salmon', 'Tuna', 'Sardines', 'Shrimps', 'Squid', 'Octopus', 'Mussels']),
  ('Dry food', ['Rice', 'Pasta', 'Spaghetti', 'Flour', 'Sugar', 'Breakfast cereal', 'Tinned tomatoes', 'Honey', 'Jam', 'Oats', 'Penne', 'Lasagne sheets', 'Gnocchi', 'Tomato passata', 'Risotto rice', 'Paella rice', 'Freekeh', 'Maftoul', 'Moghrabieh', 'Pinto beans', 'Masa flour', 'Kishk', 'Jameed']),
  ('Spices and sauces', ['Salt', 'Black pepper', 'Spices', 'Olive oil', 'Oil', 'Vinegar', 'Tomato paste', 'Ketchup', 'Mayonnaise', 'Mustard', 'Stock', 'Za’atar', 'Sumac', 'Smoked paprika', 'Pomegranate molasses', 'Balsamic vinegar', 'Sherry vinegar', 'Pesto', 'Salsa', 'Chimichurri', 'Guacamole', 'Pickles', 'Pickled turnips', 'Makdous', 'Sun-dried tomatoes', 'Orange blossom water', 'Rose water']),
  ('Cakes and sweets', ['Cake', 'Biscuits', 'Chocolate', 'Ice cream', 'Croissants', 'Doughnuts', 'Cupcakes', 'Birthday cake', 'Baklava', 'Candy', 'Chocolate cake', 'Cheesecake', 'Carrot cake', 'Pie', 'Dulce de leche']),
  ('Nuts and dried fruit', ['Nuts', 'Almonds', 'Pistachios', 'Cashews', 'Walnuts', 'Hazelnuts', 'Peanuts', 'Raisins', 'Pine nuts', 'Brazil nuts', 'Pecans', 'Macadamia nuts', 'Dried apricots']),
  ('Snacks', ['Crisps', 'Popcorn', 'Crackers']),
  ('Drinks', ['Water', 'Juice', 'Coffee', 'Tea', 'Sparkling water', 'Wine', 'Arabic coffee', 'Yerba mate']),
  ('Frozen', ['Frozen vegetables', 'Chips', 'Pizza', 'Pastry sheets']),
  ('Fasting food', ['Lentils', 'Chickpeas', 'Beans', 'Bulgur', 'Tahini', 'Halva', 'Olives', 'Hummus', 'Plant milk', 'Tofu']),
  ('Cleaning', ['Washing powder', 'Washing-up liquid', 'Dishwasher tablets', 'Bin bags', 'Sponges', 'Bleach']),
  ('Kitchen things', ['Paper towels', 'Foil', 'Baking paper', 'Cling film', 'Freezer bags', 'Food containers', 'Napkins']),
  ('Bathroom', ['Toilet paper', 'Soap', 'Shampoo', 'Toothpaste', 'Toothbrushes', 'Tissues', 'Shower gel', 'Deodorant']),
  ('Medicines', ['Plasters', 'Pain and fever relief', 'Cold and flu medicine', 'Cough syrup', 'Throat lozenges', 'Nose spray', 'Saline', 'Vitamins', 'Prescription to collect', 'Children’s fever syrup', 'Allergy tablets', 'Stomach remedy', 'Rehydration salts', 'Eye drops', 'Antiseptic', 'Burn cream', 'Insect bite cream', 'Thermometer']),
  ('Baby', ['Nappies', 'Baby wipes', 'Baby food']),
  ('School', ['Notebooks', 'Pencils', 'Pens', 'Glue stick', 'Eraser', 'Colouring pencils', 'Paper', 'Scissors', 'Ruler']),
  ('Clothes', ['Socks', 'Underwear', 'T-shirts', 'Trousers', 'Shoes', 'Shirt', 'Belt', 'Pyjamas', 'Coat', 'Hat', 'Jeans', 'Shorts', 'Jacket', 'Suit', 'Tie', 'Scarf', 'Sandals', 'Boots', 'Slippers', 'Umbrella']),
  ('Home and light', ['Light bulbs', 'Batteries', 'Candles', 'Matches']),
  ('Tools', ['Screws', 'Nails', 'Hammer', 'Screwdriver', 'Drill', 'Drill bits', 'Pliers', 'Saw', 'Glue', 'Duct tape', 'Paint', 'Paintbrush', 'Paint roller', 'Spirit level', 'Utility knife', 'Silicone', 'Ladder', 'Work gloves']),
  ('Garden', ['Garden soil', 'Seeds', 'Plants', 'Fertiliser', 'Hose', 'Rake', 'Spade', 'Secateurs', 'Barbecue charcoal', 'Weed killer', 'Grass seed', 'Lawn mower']),
  ('Pets', ['Cat food', 'Dog food', 'Cat litter', 'Pet treats']),
];

/// Kinds of shops and the groups of goods they have. A shop can be of several kinds; an empty list means that it could have anything.
const shopSells = <String, List<String>>{
  'Groceries': ['Vegetables', 'Fruit', 'Milk and eggs', 'Cheese', 'Bread', 'Chicken and poultry', 'Meat', 'Ham and cold cuts', 'Fish and seafood', 'Dry food', 'Spices and sauces', 'Cakes and sweets', 'Nuts and dried fruit', 'Snacks', 'Drinks', 'Frozen', 'Fasting food', 'Cleaning', 'Kitchen things', 'Bathroom', 'Baby', 'Home and light', 'Pets'],
  'Butcher': ['Chicken and poultry', 'Meat', 'Ham and cold cuts'],
  'Bakery': ['Bread', 'Cakes and sweets'],
  'Greengrocer': ['Vegetables', 'Fruit', 'Nuts and dried fruit'],
  'Pharmacy': ['Medicines', 'Baby', 'Bathroom'],
  'Fish shop': ['Fish and seafood'],
  'Hardware shop': ['Tools', 'Garden', 'Home and light', 'Cleaning'],
  'Clothes shop': ['Clothes'],
  'School shop': ['School'],
  'Another shop': [],
  'Deli': ['Ham and cold cuts', 'Cheese', 'Bread', 'Spices and sauces'],
  'Farmers’ market': ['Vegetables', 'Fruit', 'Milk and eggs', 'Cheese', 'Bread'],
  'Sweet shop': ['Cakes and sweets'],
  'Nut and coffee roaster': ['Nuts and dried fruit', 'Drinks', 'Snacks'],
  'Household shop': ['Kitchen things', 'Cleaning', 'Home and light', 'Bathroom'],
  'Garden centre': ['Garden'],
  'Pet shop': ['Pets'],
  'Shoe shop': [], 'Bookshop': [], 'Toy shop': [], 'Florist': [], 'Electronics shop': [], 'Furniture shop': [], 'Sports shop': [], 'Church shop': [],
};
final shopKinds = [...shopSells.keys];

/// What a kind of shop is called now. The number of it in the lists of the families stays.
String shopKindName(String k) => k == 'Groceries' ? 'Supermarket' : k;

/// Names that changed. Old lists and older versions of the app still have the first one.
const nowCalled = {'Parmesan': 'Parmigiano Reggiano', 'Prosciutto': 'Prosciutto di Parma'};

/// Food that clearly belongs to one country: its small flag stands behind the name.
const flags = {
  'Parmigiano Reggiano': 'it', 'Prosciutto di Parma': 'it', 'Mozzarella': 'it', 'Burrata': 'it', 'Mascarpone': 'it', 'Ricotta': 'it', 'Pecorino': 'it', 'Gorgonzola': 'it', 'Ciabatta': 'it', 'Focaccia': 'it', 'Gnocchi': 'it', 'Risotto rice': 'it', 'Pesto': 'it', 'Balsamic vinegar': 'it',
  'Bresaola': 'it', 'Mortadella': 'it', 'Pancetta': 'it', 'Coppa': 'it', 'Panettone': 'it',
  'Manchego': 'es', 'Serrano ham': 'es', 'Chorizo': 'es', 'Paella rice': 'es', 'Smoked paprika': 'es', 'Sherry vinegar': 'es', 'Piquillo peppers': 'es', 'Gazpacho': 'es', 'Churros': 'es',
  'Corn tortillas': 'mx', 'Masa flour': 'mx', 'Tomatillos': 'mx', 'Jalapeños': 'mx', 'Guacamole': 'mx', 'Chipotle': 'mx', 'Queso fresco': 'mx', 'Mole sauce': 'mx', 'Tostadas': 'mx', 'Achiote': 'mx',
  'Chimichurri': 'ar', 'Aji amarillo': 'pe', 'Halloumi': 'cy', 'Feta': 'gr', 'Nabulsi cheese': 'ps', 'Maftoul': 'ps', 'Taboun bread': 'ps', 'Musakhan spice': 'ps', 'Jameed': 'jo', 'Awarma': 'lb', 'Makanek': 'lb', 'Moghrabieh': 'lb', 'Aleppo pepper': 'sy',
  'Cheddar': 'gb', 'Gouda': 'nl', 'Brie': 'fr', 'Baguette': 'fr',
};

/// All other places by category, with names to tap.
const placeGroups = <(String, String, List<String>)>[
  ('office', 'Money and offices', ['Bank', 'Post office', 'Town hall', 'Tax office', 'Insurance', 'Lawyer', 'Embassy']),
  ('service', 'Services', ['Haircut', 'Dry cleaner', 'Tailor', 'Shoe repair', 'Phone shop', 'Parcel point', 'Recycling', 'Vet']),
  ('car', 'Car and travel', ['Petrol station', 'Garage', 'Car wash', 'Parking', 'Airport', 'Train station', 'Bus station']),
  ('health', 'Health', ['Doctor', 'Dentist', 'Children’s doctor', 'Eye doctor', 'Hospital', 'Emergency', 'Laboratory', 'Physiotherapist', 'Optician']),
  ('church', 'Church', ['Our church', 'Monastery']),
  ('school', 'School and lessons', ['School', 'Nursery', 'Tutor', 'Music lesson', 'Library', 'Scouts']),
  ('sport', 'Sports', ['Football', 'Swimming', 'Tennis', 'Basketball', 'Gym', 'Karate', 'Gymnastics', 'Dance', 'Running', 'Judo', 'Taekwondo', 'Martial arts', 'Squash', 'Padel', 'Table tennis', 'Volleyball', 'Handball', 'Athletics', 'Cycling', 'Horse riding', 'Climbing', 'Scuba diving', 'Rowing', 'Sailing', 'Fishing', 'Hiking', 'Skiing', 'Skating', 'Chess club']),
  ('family', 'Family and friends', ['Grandparents', 'Godparents', 'Cousins', 'Friends', 'Birthday party']),
  ('free', 'Free time', ['Park', 'Playground', 'Restaurant', 'Café', 'Beach', 'Pool', 'Cinema', 'Museum', 'Zoo', 'Hotel']),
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

/// Found by typing. Not shown as buttons, so the lists stay short.
const moreGoods = <(String, List<String>)>[
  ('Vegetables', ['Dried molokhia', 'Piquillo peppers', 'Porcini mushrooms', 'Fresh coriander', 'Dill', 'Basil', 'Rosemary', 'Thyme', 'Oregano', 'Sage', 'Chives', 'Bay leaves', 'Curry leaves', 'Lemongrass',
    'Green onions', 'Leeks', 'Celery', 'Ginger', 'Radishes', 'Beetroot', 'Sweet potatoes', 'Pumpkin', 'Green beans', 'Peas', 'Asparagus', 'Artichokes', 'Rocket', 'Kale', 'Chillies', 'Sweetcorn']),
  ('Fruit', ['Limes', 'Mandarins', 'Grapefruit', 'Blueberries', 'Raspberries', 'Mangoes', 'Pineapple', 'Papaya', 'Kiwi', 'Peaches', 'Plums', 'Cherries', 'Figs', 'Melon', 'Coconut', 'Guavas', 'Lychees', 'Persimmons', 'Loquats', 'Quinces', 'Green almonds', 'Starfruit']),
  ('Cheese', ['Labneh balls', 'Gouda', 'Brie', 'Ricotta', 'Cottage cheese', 'Paneer', 'Kashkaval', 'Pecorino', 'Gorgonzola', 'Queso fresco', 'Goat’s cheese', 'Blue cheese', 'Grated cheese', 'Cheese slices']),
  ('Milk and eggs', ['Ashta', 'Greek yoghurt', 'Laban', 'Kefir', 'Sour cream', 'Whipping cream', 'Ghee', 'Condensed milk', 'Evaporated milk']),
  ('Fish and seafood', ['Grouper', 'Sea bass', 'Sea bream', 'Cod', 'Haddock', 'Trout', 'Snapper', 'Tilapia', 'Mackerel', 'Halibut', 'Kingfish', 'Crab', 'Lobster', 'Scallops', 'Clams', 'Oysters', 'Anchovies', 'Tuna steak', 'Fresh sardines', 'Herring', 'Smoked trout', 'Smoked mackerel', 'Tinned salmon', 'Crab sticks', 'Fish roe']),
  ('Meat', ['Awarma', 'Filet mignon', 'Brisket', 'Short ribs', 'Beef strips', 'Beef cubes', 'Burgers', 'Liver', 'Lamb shanks', 'Lamb cubes', 'Rack of lamb']),
  ('Meat', ['Shawarma meat', 'Makanek']),
  ('Chicken and poultry', ['Shish tawook']),
  ('Chicken and poultry', ['Chicken drumsticks', 'Chicken tenders', 'Turkey breast', 'Quail']),
  ('Bread', ['Taboun bread', 'Tostadas', 'Taco shells', 'Pizza dough', 'Empanada dough', 'Sourdough', 'Tortillas', 'Naan', 'Bagels', 'Breadcrumbs', 'Wraps', 'Rye bread']),
  ('Dry food', ['Vermicelli', 'Lupin beans', 'Tagliatelle', 'Fusilli', 'Farfalle', 'Ravioli', 'Tortellini', 'Orzo', 'Bucatini', 'Cannellini beans', 'Semolina', 'Arepa flour', 'Hominy', 'Refried beans', 'Basmati rice', 'Jasmine rice', 'Brown rice', 'Quinoa', 'Couscous', 'Barley', 'Polenta', 'Red lentils', 'Green lentils', 'Black beans', 'Kidney beans', 'Fava beans', 'Split peas',
        'Baking powder', 'Baking soda', 'Yeast', 'Cornflour', 'Icing sugar', 'Cocoa', 'Molasses']),
  ('Dry food', ['Peanut butter', 'Maple syrup']),
  ('Spices and sauces', ['Seven spices', 'Dried mint', 'Dried limes', 'Mahlab', 'Mastic', 'Red pepper paste', 'Aleppo pepper', 'Grape molasses', 'Carob molasses', 'Dukkah', 'Tamarind', 'Musakhan spice', 'Maqluba spice', 'Truffle oil', 'Gazpacho', 'Chipotle', 'Achiote', 'Aji amarillo', 'Mole sauce', 'Dried chillies', 'Coriander seeds', 'Ground coriander', 'Cumin', 'Turmeric', 'Paprika', 'Cinnamon', 'Cardamom', 'Cloves', 'Nutmeg', 'Saffron', 'Vanilla', 'Chilli flakes', 'Soy sauce', 'Hot sauce', 'Capers', 'Coconut oil', 'Sesame oil']),
  ('Ham and cold cuts', ['Pancetta', 'Speck', 'Serrano ham', 'Coppa', 'Smoked turkey', 'Roast beef slices', 'Corned beef', 'Basturma', 'Sujuk', 'Hot dogs', 'Pâté']),
  ('Nuts and dried fruit', ['Chestnuts', 'Sunflower seeds', 'Pumpkin seeds', 'Sesame seeds', 'Chia seeds', 'Mixed seeds', 'Dried figs', 'Prunes', 'Dried cranberries']),
  ('Snacks', ['Granola bars']),
  ('Cakes and sweets', ['Ladyfingers', 'Panettone', 'Guava paste', 'Churros', 'Sponge cake', 'Fruit cake', 'Muffins', 'Brownies', 'Tart', 'Apple pie', 'Waffles', 'Pancakes', 'Macarons', 'Gingerbread', 'Dark chocolate', 'Lollipops', 'Chewing gum', 'Marshmallows', 'Marzipan', 'Pudding', 'Jelly', 'Ice lollies', 'Kunafa', 'Maamoul', 'Turkish delight', 'Cake candles']),
  ('Clothes', ['School uniform', 'Tights', 'Jumper', 'Dress', 'Skirt', 'Blouse', 'Vest', 'Trainers', 'Raincoat', 'Cap', 'Swimsuit', 'Winter gloves']),
  ('Tools', ['Tape measure', 'Spanner', 'Sandpaper', 'Wall plugs', 'Rope', 'Allen keys', 'Chisel', 'Filler', 'Masking tape', 'Cable ties', 'Padlock', 'Toolbox', 'Torch']),
  ('Garden', ['Flower pots', 'Watering can', 'Wheelbarrow', 'Garden gloves', 'Hedge trimmer', 'Sprinkler', 'Bulbs', 'Firewood', 'Insect spray']),
  ('Kitchen things', ['Paper plates', 'Paper cups', 'Straws']),
  ('Fasting food', ['Oat milk', 'Soy milk', 'Almond milk', 'Coconut milk', 'Falafel', 'Baba ganoush', 'Stuffed vine leaves', 'Lentil soup', 'Edamame', 'Nut butter', 'Tempeh', 'Plant yoghurt', 'Nut bars']),
  ('Drinks', ['Jallab', 'Espresso', 'Herbal tea', 'Sparkling juice', 'Decaf coffee']),
  ('Frozen', ['Frozen peas', 'Frozen berries', 'Frozen spinach', 'Frozen fish fillets', 'Frozen prawns', 'Dumplings', 'Puff pastry', 'Filo pastry']),
  ('Cleaning', ['Laundry liquid', 'Stain remover', 'Fabric softener', 'Surface cleaner', 'Glass cleaner', 'Toilet cleaner', 'Mop refills', 'Gloves', 'Recycling bags']),
  ('Bathroom', ['Conditioner', 'Floss', 'Mouthwash', 'Razors', 'Shaving cream', 'Hand wash', 'Cotton pads', 'Sanitary pads', 'Tampons', 'Moisturiser', 'Sunscreen', 'Lip balm', 'Hand sanitiser']),
  ('Baby', ['Nappy cream', 'Changing mats', 'Bibs', 'Bottle brushes', 'Baby shampoo']),
  ('Medicines', ['Gauze', 'Bandages', 'Medical tape', 'Instant cold packs', 'Contact lens solution', 'Ear drops', 'Travel sickness tablets', 'Hot water bottle', 'Face masks']),
  ('School', ['Highlighters', 'Markers', 'Sharpener', 'Folders', 'Sticky tape', 'Stapler', 'Staples', 'Printer ink', 'Lunch bags', 'Envelopes']),
  ('Home and light', ['Extension lead', 'Hooks', 'Filters']),
  ('Pets', ['Waste bags', 'Birdseed', 'Pet shampoo']),
];

/// Other names of the same thing. Names that could mean several things are left out on purpose.
const alsoCalled = <String, List<String>>{
  'Jibneh arabieh': ['Arabic cheese', 'Jibneh'], 'Majdouleh': ['Braided cheese', 'Majdoule'], 'Baladi cheese': ['Jibneh baladieh', 'Balady cheese'], 'Areesh': ['Arish cheese', 'Areesheh'], 'Nabulsi cheese': ['Nabulsi', 'Jibneh nabulsieh'], 'Akkawi': ['Akkawi cheese', 'Ackawi'], 'Shanklish': ['Shankleesh', 'Chanklich'],
  'Secateurs': ['Pruning shears', 'Garden scissors'], 'Spade': ['Shovel'], 'Torch': ['Flashlight'], 'Spirit level': ['Level', 'Water level'], 'Utility knife': ['Box cutter', 'Stanley knife'], 'Tie': ['Necktie'], 'Trainers': ['Sneakers'], 'Jumper': ['Sweater', 'Pullover'], 'Jacket': ['Blazer'],
  'Pain and fever relief': ['Painkillers', 'Headache tablets'], 'Throat lozenges': ['Cough drops'], 'Nose spray': ['Nasal spray'], 'Saline': ['Saline solution', 'Salt water spray'], 'Prescription to collect': ['Prescription'], 'Allergy tablets': ['Antihistamine', 'Hay fever tablets'], 'Insect bite cream': ['Mosquito bite cream'], 'Barbecue charcoal': ['Charcoal', 'Coal'],
  'Beef fillet': ['Fillet', 'Beef tenderloin', 'Tenderloin'], 'Filet mignon': ['Filet mignon medallions'], 'Minced beef': ['Ground beef', 'Beef mince'], 'Minced chicken': ['Chicken mince', 'Ground chicken'], 'Minced lamb': ['Ground lamb', 'Lamb mince'],
  'Molokhia': ['Mloukhieh', 'Mulukhiyah', 'Molokheya', 'Jute leaves'], 'Kafta': ['Kofta', 'Kefta'], 'Kibbeh': ['Kibbe', 'Kubbeh'], 'Custard apple': ['Ishta fruit', 'Ishtah', 'Butter apple', 'Sugar apple', 'Cherimoya'], 'Ashta': ['Clotted cream', 'Kashta'], 'Prickly pears': ['Cactus fruit', 'Cactus pear', 'Sabr', 'Sabbar'], 'Dragon fruit': ['Pitaya'], 'Passion fruit': ['Maracuja'],
  'Jameed': ['Dried yoghurt', 'Dried yogurt'], 'Freekeh': ['Frikeh', 'Farik'], 'Maftoul': ['Palestinian couscous'], 'Moghrabieh': ['Lebanese couscous', 'Pearl couscous'], 'Ka’ak': ["Ka'ak", 'Kaak'], 'Vine leaves': ['Grape leaves'], 'Saj bread': ['Markouk', 'Shrak'], 'Orange blossom water': ['Orange flower water'], 'Makdous': ['Stuffed aubergines in oil'], 'Seven spices': ['Baharat'], 'Arabic coffee': ['Turkish coffee'], 'Shish tawook': ['Shish taouk'],
  'Risotto rice': ['Arborio rice', 'Carnaroli rice'], 'Tomato passata': ['Passata'], 'Lasagne sheets': ['Lasagne', 'Lasagna'], 'Masa flour': ['Masa harina'], 'Yuca': ['Cassava', 'Manioc'], 'Plantains': ['Cooking bananas'], 'Jalapeños': ['Jalapenos'], 'Yerba mate': ['Mate tea'], 'Arepa flour': ['Masarepa'], 'Smoked paprika': ['Pimentón'], 'Lupin beans': ['Turmus'],
  'Prosciutto di Parma': ['Prosciutto', 'Parma ham', 'Prosciutto crudo'], 'Parmigiano Reggiano': ['Parmesan', 'Parmesan cheese', 'Parmigiano'], 'Turkey slices': ['Sliced turkey'], 'Serrano ham': ['Jamón', 'Jamón serrano'], 'Basturma': ['Pastirma', 'Pastourma'], 'Sujuk': ['Soujouk', 'Sucuk'], 'Mortadella': ['Bologna'], 'Hot dogs': ['Frankfurters'], 'Smoked salmon': ['Lox'],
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
