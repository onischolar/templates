#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let get(k) = meta.at(k, default: "")
  let short = if meta.is_blind { "" } else { get("short_author") }
  let head = context {
    let p = counter(page).get().first()
    if p == 1 {
      align(left, text(size: 6pt)[ESAIM: Mathematical Modelling and Numerical Analysis])
    } else {
      grid(columns: (1fr, 8fr, 1fr), align: (left, center, right),
        if calc.even(p) { text(size: 8pt,str(p)) } else { [] },
        text(size: 8pt, upper(if calc.even(p) { short } else { get("short_title") })),
        if calc.odd(p) { text(size: 8pt,str(p)) } else { [] })
    }
  }
  set document(title: if meta.title in ("", none, []) { "Untitled manuscript" } else { meta.title }, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 127pt, right: 110pt, top: 117pt, bottom: 151pt),
    header: head, header-ascent: 13%,
    footer: context { if counter(page).get().first() == 1 { align(center, text(size: 7pt)[1]) } })
  set text(font: ("Latin Modern Roman",)+latin-serif, size: 10pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2pt, spacing: 2pt, first-line-indent: (amount: 1em,all: false), justify: true)
  set heading(numbering: "1.1.")
  show heading: set block(sticky: true, above: 10pt, below: 3pt)
  show heading: set text(size: 10pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 3): set text(style:"italic")
  let statements=env-kinds.filter(k=>k!="proof")
  let section-number(n)=numbering("1.1",calc.max(1,counter(heading).get().first()),n)
  set math.equation(numbering:n=>[(#section-number(n))],number-align:right)
  show figure.where(kind:"theorem"):set figure(numbering:section-number)
  show figure.where(kind:"lemma"):set figure(numbering:section-number)
  show figure.where(kind:"proposition"):set figure(numbering:section-number)
  show figure.where(kind:"corollary"):set figure(numbering:section-number)
  show figure.where(kind:"definition"):set figure(numbering:section-number)
  show figure.where(kind:"example"):set figure(numbering:section-number)
  show figure.where(kind:"remark"):set figure(numbering:section-number)
  show figure.where(kind:"algorithm"):set figure(numbering:section-number)
  show heading.where(level:1):it=>{
    counter(math.equation).update(0)
    for k in statements{counter(figure.where(kind:k)).update(0)}
    it
  }
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set align(center)
  show figure.caption: set text(size: 8pt)
  set table(inset: (x: 2pt, y: 2pt))
  show table: set text(size: 9pt)
  show regex("[!-~]{48,}"): s => s.text.clusters().chunks(9).map(x => x.join("")).join(sym.zws)
  align(center, block(sticky: true, above: 29pt, below: 12pt, strong(upper(meta.title))))
  if authors.len() > 0 {
    align(center, block(sticky: true, below: 8pt, text(size: 9pt, upper(authors.map(a=>a.name).join(", ", last: " and ")))))
  }
  if not meta.is_blind and "dedication" in slots { align(center, emph(slots.dedication)) }
  if "abstract" in slots {
    block(inset: (x: 35pt), above: 16pt, below: 12pt, text(size: 8pt)[#strong[Abstract.] #slots.abstract])
  }
  if get("submission_date")!=""{footnote(numbering:i=>"",[Date: #get("submission_date")])}
  if get("msc_primary") != "" or get("msc_secondary") != "" or meta.keywords_list.len() > 0 {
    block(inset:(x:35pt),below:8pt,text(size:8pt,{
      if get("msc_primary") != "" or get("msc_secondary") != "" {
        [2020 Mathematics Subject Classification. #if get("msc_primary") != "" [Primary #get("msc_primary").] #if get("msc_secondary") != "" [Secondary #get("msc_secondary").]]
        parbreak()
      }
      if meta.keywords_list.len() > 0 [Key words and phrases. #meta.keywords_list.join(", ").]
    }))
  }
  counter(footnote).update(0)
  slots.body
  if not meta.is_blind {
    for (k, n) in (("acknowledgements","Acknowledgments"), ("funding","Funding"), ("author-contributions","Author Contributions")) {
      if k in slots { heading(numbering: none,n);slots.at(k) }
    }
  }
  if "appendix" in slots {
    counter(heading).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context {
      let n=counter(heading).get().first()
      block(above:10pt,below:3pt,sticky:true,align(center,strong([Appendix #numbering("A",n). #h.body])))
    }
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    let appnum(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:"theorem"):set figure(numbering:appnum)
    show figure.where(kind:"lemma"):set figure(numbering:appnum)
    show figure.where(kind:"proposition"):set figure(numbering:appnum)
    show figure.where(kind:"corollary"):set figure(numbering:appnum)
    show figure.where(kind:"definition"):set figure(numbering:appnum)
    show figure.where(kind:"example"):set figure(numbering:appnum)
    show figure.where(kind:"remark"):set figure(numbering:appnum)
    show figure.where(kind:"algorithm"):set figure(numbering:appnum)
    let nodes=slots.appendix.at("children",default:(slots.appendix,))
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
    for e in nodes{if e.func()==heading and e.depth==1{counter(math.equation).update(0);for k in statements{counter(figure.where(kind:k)).update(0)}};e}
  }
  if slots.bibliography not in (none,[],[ ]) or slots.at("bib_manual",default:none) not in (none,[],[ ]) { heading(numbering: none)[References]; if slots.bibliography not in (none,[],[ ]){render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt)}else{slots.bib_manual} }
  if not meta.is_blind {
    for a in authors {
      let unit = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")
      let address = a.at("address", default: "")
      let mail = a.at("email", default: "")
      let current=a.at("present_address",default:"")
      let note=a.at("note",default:"")
      let orcid=a.at("orcid",default:"")
      let corresponding=a.at("corresponding",default:false)
      if unit not in ("",none) or address != "" or mail != "" or current!="" or note!="" or orcid!="" or corresponding {
        block(text(size: 8pt)[#smallcaps(a.name) #if unit not in ("",none) { [, #smallcaps(unit)] }#if address != "" { [, #address] }#if mail != "" { linebreak(); [#emph[Email address:] #link("mailto:" + mail, mail)] }#if current!="" {linebreak();[#emph[Current address:] #current]}#if note!=""{linebreak();note}#if orcid!=""{linebreak();[ORCID: #orcid]}#if corresponding{linebreak();[Corresponding author]}])
      }
    }
    if get("contact_details")!=""{block(text(size:8pt)[#get("contact_details")])}
    slots.at("author-contact",default:[])
    slots.at("author-notes",default:[])
    slots.at("author-note",default:[])
    slots.at("present-address",default:[])
  }
}
