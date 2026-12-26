#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib


#let oni-template(meta: (:), slots: (:)) = {
  // Truncate the running title at a full Latin word; CJK grapheme boundaries remain valid.
  let short-word(v, n, suffix: "") = {
    let c = v.clusters()
    if c.len() <= n { return v }
    let word = regex("[\\p{Latin}\\p{N}\\p{M}]")
    let k = calc.max(0, n)
    let boundary = k
    if k > 0 and c.at(k - 1).match(word) != none and c.at(k).match(word) != none {
      while k > 0 and c.at(k - 1).match(word) != none { k -= 1 }
    }
    while k > 0 and c.at(k - 1).match(regex("^\\s$")) != none { k -= 1 }
    if k == 0 {
      // An overlong initial token is omitted rather than split.
      let rest = c.slice(boundary).join("").replace(regex("^\\S+\\s*"), "")
      if rest != "" and rest != v { short-word(rest, n, suffix: suffix) } else { "" }
    } else { c.slice(0, k).join("") + suffix }
  }

  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  show: oni-academic-defaults
  let head = meta.at("running_head", default: "")
  let run = upper(if head == "" { meta.title } else { head }).clusters()
  let short = short-word(run.join(""), 50)
  set document(title: meta.title, author: meta.authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, header-ascent: 0.5in, header: context {
    set text(font: latin-serif, size: 12pt)
    grid(columns: (1fr, auto), column-gutter: 1em, short, counter(page).display())
  })
  set text(font: latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: 12pt, spacing: 12pt, first-line-indent: (amount: 0.5in, all: true))
  set heading(numbering: none)
  set math.equation(numbering:"(1)")
  show ref: it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}
    else if it.element!=none and it.element.func()==figure and it.element.supplement==[Appendix]{
      let e=it.element
      let tag=numbering(e.numbering,..counter(figure.where(kind:e.kind)).at(e.location()))
      link(it.target,if tag in ([],[ ]){[Appendix]}else{[Appendix #tag]})
    }else{it}
  }
  show heading.where(level: 1): set block(above: 12pt, below: 12pt, sticky: true)
  show heading.where(level: 2): set block(above: 12pt, below: 12pt, sticky: true)
  show heading.where(level: 3): set block(above: 12pt, below: 12pt, sticky: true)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt)
  show heading.where(level: 2): set par(first-line-indent: 0pt)
  show heading.where(level: 3): set par(first-line-indent: 0pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): it => [#strong[#it.body.]#h(0.3em)]
  show heading.where(level: 5): it => [#strong[#emph[#it.body.]]#h(0.3em)]
  show quote.where(block: true): it => block(inset: (left: 0.5in), above: 12pt, below: 12pt, {
    set par(first-line-indent: (amount: 0.5in, all: false))
    it.body
    if it.attribution != none { [ — #it.attribution] }
  })
  show figure: set align(left)
  show figure: item => {
    show block.where(above: 0.35em): note => {
      set par(first-line-indent: 0pt, leading: 12pt, spacing: 12pt)
      show text: set text(size: 12pt)
      show regex("^Note\\."): emph
      note
    }
    item
  }
  show figure.caption: set par(first-line-indent: 0pt, leading: 12pt)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => context {
    if it.kind == table or it.kind == image {
      align(left)[
        #strong[#it.supplement #it.counter.display(it.numbering)]
        #linebreak()
        #emph(it.body)
      ]
    } else { it }
  }

  v(3 * 24pt)
  let title-content = align(center)[
    #set par(first-line-indent: 0pt, spacing: 12pt, leading: 12pt)
    *#meta.title*
    #if not meta.is_blind and meta.authors.len() > 0 {
      v(24pt)
      let affs(a) = a.at("affiliation_list",default:()).map(u=>{let n=u.at("name",default:"");let x=meta.authors.map(a=>a.at("affiliation_list",default:())).flatten().find(v=>v.at("name",default:"")==n and v.at("name_en",default:"") not in ("",none));if x!=none{x.name_en}else{n}}).filter(s=>s not in ("",none)).dedup()
      let affiliations = meta.authors.map(affs).flatten().dedup()
      let byline = meta.authors.map(a => {
        if affiliations.len() > 1 and affs(a).len() > 0 {
          let ns = affs(a).map(s => str(affiliations.position(it => it == s) + 1))
          [#a.name#super(ns.join(","))]
        } else { a.name }
      })
      byline.join([, ], last: if byline.len() > 2 { [, and ] } else { [ and ] })
      for (i, aff) in affiliations.enumerate() {
        parbreak()
        if affiliations.len() > 1 { super(str(i + 1)) }
        aff
      }
    }
  ]
  title-content
  if not meta.is_blind and ("author-note" in slots or "acknowledgements" in slots) {
    context v(calc.max(24pt, 4.5in - 72pt - measure(title-content, width: 6.5in).height))
    align(center, strong[Author Note])
    if "author-note" in slots { slots.at("author-note") }
    if "acknowledgements" in slots { slots.acknowledgements }
  }
  pagebreak()
  if "abstract" in slots {
    align(center, strong[Abstract])
    block({
      set par(first-line-indent: 0pt)
      slots.abstract
    })
    if meta.keywords_list.len() > 0 [#emph[Keywords:] #meta.keywords_list.join(", ")]
    pagebreak()
  }
  align(center, strong(meta.title))
  oni-run-in-headings(slots.body)
  if slots.bibliography != none and slots.bibliography != [] {
    pagebreak()
    heading[References]
    render-bib(slots.bibliography, leading: 12pt, entry-spacing: 12pt, hanging-indent: 0.5in)
  }
  if slots.at("appendix",default:none) not in (none,[],[ ]){
    let material=slots.appendix
    let pieces=if material.func()==[].func(){material.children}else{(material,)}
    let breaks=range(pieces.len()).filter(k=>pieces.at(k).func()==heading and pieces.at(k).at("depth",default:1)==1)
    let prefix=if breaks.len()>0{pieces.slice(0,breaks.first())}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    let lead=if anchored{prefix.slice(0,-1)}else{prefix}
    let n=calc.max(1,breaks.len())
    for i in range(n){
      pagebreak(weak:true)
      if i==0 and anchored{anchor}
      let letter=numbering("A",i+1)
      let payload=if breaks.len()>0{pieces.slice(breaks.at(i)+1,breaks.at(i+1,default:pieces.len()))}else{pieces}
      let combined=if i==0{lead+payload}else{payload}
      let visible=combined.filter(x=>x not in ([],[ ]) and x.func()!=parbreak and x.func()!=(context {}).func())
      let lone=visible.len()==1 and (
        (visible.first().func()==figure and visible.first().kind in (image,table))
        or repr(visible.first()).starts-with("styled(child: context()")
      )
      let appendix-heading=heading[Appendix#if n>1{[ #letter]}]
      if breaks.len()>0 { labelled-heading(pieces.at(breaks.at(i)),appendix-heading) } else { appendix-heading }
      if breaks.len()>0{align(center,strong(pieces.at(breaks.at(i)).body))}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:x=>[#letter#x])
        set math.equation(numbering:x=>[(#letter#x)])
        if lone{
          set figure(supplement:[Appendix],numbering:x=>if n>1{letter}else{[]})
          show figure: set align(center)
          show figure.caption: cap=>if breaks.len()==0{block(width:100%,align(center,strong(cap.body)))}else{[]}
          oni-run-in-headings(combined.join())
        }else{oni-run-in-headings(combined.join())}
      }
    }
  }
}
