# Apply coupons to a cart holding the "Holy" sock ($99.99). Coupons need a logged-in customer.
# Relies on the demo coupons the orders service seeds on first start (SAVE5, EXPIRED15). Assumes the
# demo user's cart starts empty.
base_url = ENV["URL"]

visit("http://#{base_url}/")
first(:link, "Login").click
fill_in "username", with: "user"
fill_in "password", with: "password"
click_button("Log in")
assert! page.has_content?("Logged in as User Name")

click_link "Holy"

assert! page.has_content?("0 items in cart")

click_link "Add to cart"
assert! page.has_content?("1 item(s) in cart")
click_link("1 item(s) in cart")
assert! page.has_content?("Shopping cart")

# An expired coupon is refused and no discount is shown
fill_in "coupon-code", with: "EXPIRED15"
click_button "coupon-apply"
assert! page.has_content?("Coupon EXPIRED15 is not valid.")
assert! page.has_no_css?("#orderDiscountRow", visible: true)

# A fixed coupon takes $5 off the item subtotal; shipping is unchanged
fill_in "coupon-code", with: "save5"
click_button "coupon-apply"
assert! page.has_content?("Coupon SAVE5 applied. You save $5.00.")
assert! page.has_css?("#orderDiscount", text: "-$5.00")
assert! page.has_css?("#orderGrandTotal", text: "$99.98")

# The coupon can be removed again
click_link "Remove"
assert! page.has_no_css?("#orderDiscountRow", visible: true)
assert! page.has_css?("#orderGrandTotal", text: "$104.98")
