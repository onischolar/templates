#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default:"review-copy")
  let is-title = mode == "title-page"
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k,title) = {
    if has(k) {
      let content=slot(k)
      let cs=content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    }
  }
  let field(k,title) = {
    let v=get(k)
    if v not in ("",none,[]) { [#strong(title) #v]; parbreak() }
  }
  set document(title:if meta.title=="" {"Untitled manuscript"} else {meta.title}, author:authors.map(a=>a.name))
  set page(paper:"a4", margin:(top: 2.7cm,bottom: 3.5cm,left: 2.8cm,right: 2.9cm), numbering:none, number-align: bottom+right)
  set text(font:("Cambria",) + latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1cm,all:true),leading:1pt,spacing:1pt,justify:true)
  set heading(numbering:none)
  show heading: set text(size:11pt,weight:"bold")
  show heading: set block(above:10pt,below:3pt,sticky:true)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading.where(level:5): set text(weight:"regular")
  show heading.where(level:6): set text(weight:"regular",style:"italic")
  show heading.where(level:1): it => block(width:100%,sticky:true,upper(it.body))
  show heading.where(level:3): set heading(numbering:(..n)=>numbering("1.",n.pos().last()))
  show heading.where(level:3): set text(weight:"bold",style:"normal")
  show heading.where(level:4): it => block(sticky:true,[#it.body.])
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:8pt,below:8pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:12pt,below:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:14pt,gap:5pt)
  let independent-references() = {
    if has("bibliography") {
      block(sticky:true,above:10pt,below:3pt, strong("Literature cited"))
      render-bib(slots.bibliography,size:9pt,leading:1pt,entry-spacing:2pt)
    } else if has("bib_manual") {
      block(sticky:true,above:10pt,below:3pt, strong("Literature cited"))
      slot("bib_manual")
    }
  }
  if mode == "supplement" {
    if meta.title!="" {block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    part("supporting-information","Supporting information")
    part("appendix","Appendix")
    independent-references()
  } else if mode == "figures-file" {
    part("figures","Figures")
    independent-references()
  } else if mode == "tables-file" {
    part("tables","Tables")
    independent-references()
  } else {
  if meta.title!="" {
    block(width:100%,below:12pt,sticky:authors.len()>0,text(size:18pt,weight:"bold",meta.title))
  }
  if authors.len()>0 {
    {
      set par(first-line-indent:0pt,justify:false)
      block(width:100%,below:8pt,{
        for (i,a) in authors.enumerate() {
          if i>0 { if i==authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
          if marks.len()>0 {super(marks.join(","))}
        }
      })
      if all-units.len()>0 {text(size:9pt,all-units.enumerate().map(((i,u))=>[#super(str(i+1)) #u]).join([; ]));parbreak()}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {
        let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none))
        contacts=if eligible.len()>0 {(eligible.first(),)} else {()}
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email=a.at("email",default:"")
        if email not in ("",none) {[, #link("mailto:"+email,email)]}
        parbreak()
      }
      if has("correspondence") {slot("correspondence");parbreak()}
    }
  }
  if not is-title {

  if has("abstract") {
    block(sticky:true,above:12pt,below:1pt,text(weight:"bold",style:"italic","Abstract"))
    if has("abstract") {set par(first-line-indent:(amount:1cm,all:true));strong(slot("abstract"));parbreak()}
  }
  if meta.keywords_list.len()>0 {[#strong("Keywords:") #meta.keywords_list.join(", ")];parbreak()}

  part("introduction","Introduction")
  part("methods","Materials and Methods")
  part("results","Results")
  if has("body") {
    slot("body")
    parbreak()
  }
  part("discussion","Discussion")
  part("conclusion","Conclusions")
  if named {part("acknowledgements", "Acknowledgements")}
  if named {part("funding", "Funding")}
  if named {part("competing-interests", "Conflicts of interest")}
  if has("bibliography") {
    block(sticky:true,above:10pt,below:3pt, strong("Literature cited"))
    render-bib(slots.bibliography,size:9pt,leading:1pt,entry-spacing:2pt)
  }

  part("tables", "Tables")
  part("figures", "Figures")
  part("figure-legends", "Figure legends")
  if has("appendix") {part("appendix","Appendix")}
  }
  }
}
