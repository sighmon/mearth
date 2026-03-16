module ApplicationHelper
  def page_title
    [@page_title, "Mearth"].compact.join(" | ")
  end

  def meta_description
    @page_description
  end

  def meta_keywords
    @page_keywords
  end
end
