setup.push ->

  ui.menu.items.downloadSVG = new MenuItem
    itemid: "download-as-SVG-item"

    refreshAfterVisible: ->
      # TODO refactor these variable names, theyre silly
      $link = q("#download-svg-link")
      if @disabled
        $link.removeAttribute("href")
        $link.removeAttribute("download")
      else
        $link.setAttribute("href", io.makeBase64URI())
        $link.setAttribute("download", ui.file.name)
      $($link).one 'click', ->
        trackEvent "Download", "SVG", ui.file.name


  ui.menu.items.downloadPNG = new MenuItem
    itemid: "download-as-PNG-item"

    refreshAfterVisible: ->
      @updateLink()
      $(q("#download-png-link")).one 'click', ->
        trackEvent "Download", "PNG", ui.file.name

    updateLink: ->
      $link = q("#download-png-link")
      if @disabled
        $link.removeAttribute("href")
        $link.removeAttribute("download")
      else
        size = ui.menu.items.pngSize.exportSize()
        $link.setAttribute("href", io.makePNGURI(ui.elements, undefined, size))
        $link.setAttribute("download", ui.file.name.replace("svg", "png"))


  # Width x height boxes for the PNG export, shown above "Download as PNG".
  # The two sides stay locked to the drawing's aspect ratio.
  ui.menu.items.pngSize = new MenuItem
    itemid: "png-size-item"

    closeOnClick: false

    # Multiplier on the drawing's natural size. Kept as a scale rather than
    # pixels so it still makes sense after the drawing changes size.
    scale: 1

    natural: ->
      io.pngNaturalSize(ui.elements)

    exportSize: ->
      # undefined means "natural size", which keeps the original export path
      return undefined if @scale is 1
      n = @natural()
      { width: Math.round(n.width * @scale), height: Math.round(n.height * @scale) }

    refreshAfterVisible: ->
      @showValues()

    showValues: (except) ->
      n = @natural()
      @$width.val  Math.round(n.width  * @scale) unless except is "width"
      @$height.val Math.round(n.height * @scale) unless except is "height"

    setFrom: (dimension, value) ->
      n = @natural()
      value = parseFloat value
      # Ignore blanks and junk while the user is still typing
      return false unless n.width > 0 and n.height > 0 and value > 0
      max = io.MAX_PNG_DIMENSION
      @scale = Math.min(value / n[dimension], max / n.width, max / n.height)
      true

    linkSoon: ->
      # Regenerating a big PNG on every keystroke is slow, so wait a beat
      clearTimeout @_linkTimer
      @_linkTimer = setTimeout (-> ui.menu.items.downloadPNG.updateLink()), 250

    bindInputs: ->
      @$width  = @$rep.find("#png-width-input")
      @$height = @$rep.find("#png-height-input")

      for dimension in ["width", "height"]
        do (dimension) =>
          $input = @["$#{dimension}"]
          $input.on "input", =>
            if @setFrom(dimension, $input.val())
              @showValues(dimension)
              @linkSoon()
          # On blur/enter, tidy both boxes (rounding, capping, bad input)
          $input.on "change", => @showValues()
          $input.on "keydown", (e) => $input.blur() if e.which is 13

      @$rep.find("#png-size-reset").on "click", =>
        @scale = 1
        @showValues()
        @linkSoon()

  ui.menu.items.pngSize.bindInputs()

