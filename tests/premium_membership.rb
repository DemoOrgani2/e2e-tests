# Premium membership: join (paid with the demo user's saved card), member prices in the basket, cancel and
# resume. Uses a cart holding the "Holy" sock ($99.99): members pay $99.99 - $10.00 and no shipping.
# Assumes the demo user starts as a non-member with an empty cart. Cancelling keeps Premium until the end of the
# paid year, so to run this again (or apply_coupon.rb, which expects regular prices) end the membership first with
# the orders admin API: POST /memberships/<customerId>/revoke with the X-Admin-Token header.
base_url = ENV["URL"]

visit("http://#{base_url}/")
first(:link, "Login").click
fill_in "username", with: "user"
fill_in "password", with: "password"
click_button("Log in")
assert! page.has_content?("Logged in as User Name")
assert! page.has_content?("Join Premium")

# Product pages show what members pay
click_link "Holy"
assert! page.has_content?("$89.99 with Premium")
click_link "Add to cart"
assert! page.has_content?("1 item(s) in cart")

# Not a member yet: regular prices, and the basket offers Premium with its price
click_link("1 item(s) in cart")
assert! page.has_content?("Shopping cart")
assert! page.has_css?("#orderGrandTotal", text: "$104.98")
assert! page.has_content?("Save $14.99 on this order with Premium")
assert! page.has_content?("Premium costs $9.99 a year")

# Join from the basket; the charge is confirmed first
accept_confirm(/\$9\.99 a year/) do
  click_button "Join Premium for $9.99"
end
assert! page.has_content?("Premium member")
assert! page.has_css?("#orderMemberDiscount", text: "-$10.00")
assert! page.has_css?("#orderShipping", text: "Free")
assert! page.has_css?("#orderGrandTotal", text: "$89.99")
assert! page.has_content?("Premium member: you save $14.99 on this order")

# Membership page: renewal date and fees paid
visit("http://#{base_url}/customer-membership.html")
assert! page.has_content?("Renews on")
assert! page.has_content?("Membership fees paid: $9.99")

# Cancelling stops renewal but keeps Premium until the end of the paid year
accept_confirm do
  click_button "Cancel membership"
end
assert! page.has_content?("You keep Premium until")
assert! page.has_content?("Premium member")

# ...and can be undone
click_button "Keep my membership"
assert! page.has_content?("will renew on")
