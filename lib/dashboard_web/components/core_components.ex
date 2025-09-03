defmodule DashboardWeb.CoreComponents do
  @moduledoc """
  Provides core UI components.

  At first glance, this module may seem daunting, but its goal is to provide
  core building blocks for your application, such as tables, forms, and
  inputs. The components consist mostly of markup and are well-documented
  with doc strings and declarative assigns. You may customize and style
  them in any way you want, based on your application growth and needs.

  The foundation for styling is Tailwind CSS, a utility-first CSS framework,
  augmented with daisyUI, a Tailwind CSS plugin that provides UI components
  and themes. Here are useful references:

    * [daisyUI](https://daisyui.com/docs/intro/) - a good place to get
      started and see the available components.

    * [Tailwind CSS](https://tailwindcss.com) - the foundational framework
      we build on. You will use it for layout, sizing, flexbox, grid, and
      spacing.

    * [Phoenix.Component](https://hexdocs.pm/phoenix_live_view/Phoenix.Component.html) -
      the component system used by Phoenix. Some components, such as `<.link>`
      and `<.form>`, are defined there.

  """
  use Phoenix.Component
  use Gettext, backend: DashboardWeb.Gettext

  alias Phoenix.LiveView.JS

  ## JS Commands

  def show(js \\ %JS{}, selector) do
    JS.show(js,
      to: selector,
      time: 300,
      transition:
        {"transition-all ease-out duration-300",
         "opacity-0 translate-y-4 sm:translate-y-0 sm:scale-95",
         "opacity-100 translate-y-0 sm:scale-100"}
    )
  end

  def hide(js \\ %JS{}, selector) do
    JS.hide(js,
      to: selector,
      time: 200,
      transition:
        {"transition-all ease-in duration-200", "opacity-100 translate-y-0 sm:scale-100",
         "opacity-0 translate-y-4 sm:translate-y-0 sm:scale-95"}
    )
  end

  @doc """
  Translates an error message using gettext.
  """
  def translate_error({msg, opts}) do
    # When using gettext, we typically pass the strings we want
    # to translate as a static argument:
    #
    #     # Translate the number of files with plural rules
    #     dngettext("errors", "1 file", "%{count} files", count)
    #
    # However the error messages in our forms and APIs are generated
    # dynamically, so we need to translate them by calling Gettext
    # with our gettext backend as first argument. Translations are
    # available in the errors.po file (as we use the "errors" domain).
    if count = opts[:count] do
      Gettext.dngettext(DashboardWeb.Gettext, "errors", msg, msg, count, opts)
    else
      Gettext.dgettext(DashboardWeb.Gettext, "errors", msg, opts)
    end
  end

  @doc """
  Translates the errors for a field from a keyword list of errors.
  """
  def translate_errors(errors, field) when is_list(errors) do
    for {^field, {msg, opts}} <- errors, do: translate_error({msg, opts})
  end

  ## CUSTOM COMPONENTS (WIP)

  @doc """
  Pinned grouped menu (DaisyUI v5) avec sections sticky.

  ## Props
    * `:groups`    – map `%{"A" => ["Ant-Man", ...]}` ou liste `[{"A", [...]}, ...]`
                     Les items peuvent être :
                       - "Batman" (string) -> href construit via `base_to` + slug
                       - {"Batman", "/heroes/batman"} (tuple)
                       - %{label: "Batman", href: "/heroes/batman"} (map)
    * `:base_to`   – préfixe URL pour auto-générer les href quand item est une string
    * `:height`    – classe Tailwind de hauteur (ex: "max-h-96")
    * `:menu_class`– classes supplémentaires sur le <ul class="menu">
    * `:link_class`– classes supplémentaires sur les <a>
    * `:title_class`– classes supplémentaires sur les titres de section sticky

  ## Slots
    * `:item` – contenu custom de l’ancre. Reçoit `:item` et `:href`.
  """
  attr :groups, :any, required: true
  attr :base_to, :string, default: nil
  attr :height, :string, default: "max-h-96"
  attr :menu_class, :string, default: nil
  attr :link_class, :string, default: "justify-start"
  attr :title_class, :string, default: nil

  slot :item do
    attr :item, :any
    attr :href, :string
  end

  def pinned_menu(assigns) do
    groups = normalize_groups(assigns.groups)
    assigns = assign(assigns, groups: groups)

    ~H"""
    <nav class="overflow-y-auto">
      <ul class={[
        "menu menu-vertical bg-base-100 rounded-box w-full p-0",
        @menu_class
      ]}>
        <%= for {section, items} <- @groups do %>
          <li class={[
            "menu-title sticky top-0 z-[1] bg-base-200/90 backdrop-blur",
            "supports-[backdrop-filter]:bg-base-200/70 text-base-content/70",
            @title_class
          ]}>
            <span>{section}</span>
          </li>

          <%= for item <- items do %>
            <% href = item_href(item, @base_to) %>
            <li>
              <a href={href} class={["gap-2", @link_class]}>
                <%= if @item != [] do %>
                  {render_slot(@item, item: item, href: href)}
                <% else %>
                  {item_label(item)}
                <% end %>
              </a>
            </li>
          <% end %>
        <% end %>
      </ul>
    </nav>
    """
  end

  ## Helpers

  defp normalize_groups(groups) when is_map(groups),
    do: groups |> Enum.sort_by(fn {k, _} -> k end, :asc)

  defp normalize_groups(groups) when is_list(groups) do
    cond do
      Enum.all?(groups, &match?({_k, _v}, &1)) ->
        groups

      Enum.all?(groups, &match?(%{section: _, items: _}, &1)) ->
        Enum.map(groups, &{&1.section, &1.items})

      true ->
        raise ArgumentError,
              "pinned_menu :groups must be a map or a list of {section, items} or %{section, items}"
    end
  end

  defp item_label(item) when is_binary(item), do: item
  defp item_label({label, _href}) when is_binary(label), do: label
  defp item_label(%{label: label}) when is_binary(label), do: label
  defp item_label(other), do: inspect(other)

  defp item_href(%{href: href}, _), do: href
  defp item_href({_, href}, _) when is_binary(href), do: href

  defp item_href(item, base) when is_binary(item) and is_binary(base),
    do: base <> "/" <> slug(item)

  defp item_href(_item, _base), do: "#"

  defp slug(text) do
    text
    |> String.downcase()
    |> String.normalize(:nfd)
    # retire diacritiques
    |> String.replace(~r/\p{Mn}/u, "")
    # retire ponctuation
    |> String.replace(~r/[^a-z0-9\s-]/u, "")
    # espaces -> tirets
    |> String.replace(~r/\s+/u, "-")
  end
end
