#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let g(k) = meta.at(k, default: "")
  let parts = (("abstract-background", "Background"), ("abstract-objectives", "Objectives"),
    ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
  let foot = context {
    if calc.odd(counter(page).get().first()) { align(right,text(size:8pt,counter(page).display("1"))) }
    else { align(left,text(size:8pt,counter(page).display("1"))) }
  }
  let head = context {
    let p=counter(page).get().first()
    if p > 1 {
      if calc.odd(p) { align(right, text(size:8pt,g("short_title"))) }
      else if not meta.is_blind { align(left,text(size:8pt,g("short_author"))) }
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:80.7pt,top:103.6pt,bottom:145pt), header:head,footer:foot)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,justify:true, first-line-indent:(amount:10pt,all:false))
  set heading(numbering:"1.1.1")
  show heading: set block(sticky:true,above:10pt,below:3pt)
  show heading: set text(size:10.9pt,weight:"bold")
  show heading.where(level:3): set text(size:10pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size:10pt,weight:"regular",style:"italic")
  show figure.where(kind:image): f => {
    show grid: g => block(breakable: false, sticky: true, g)
    f
  }
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set align(center)
  set figure.caption(separator:[. ])
  set table(inset:(x:2pt,y:3pt))
  show table: set text(size:9pt)
  set math.equation(numbering:"(1)")
  show regex("[!-~]{55,}"): x=>x.text.clusters().chunks(10).map(y=>y.join("")).join(sym.zws)
  block(sticky:true,below:10pt,text(size:14.3pt,weight:"bold",meta.title))
  for a in authors {
    let u=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup().join("; ")
    block(below:2pt)[#text(size:12pt,upper(a.name))#if a.at("corresponding",default:false){super("*")}#if u!=none and u!=""{[, #u]}]
  }
  if "abstract" in slots or parts.any(((k,v))=>k in slots) {
    block(above:9pt,below:7pt,{
      set text(size:9pt);set par(first-line-indent:0pt)
      if parts.any(((k,v))=>k in slots) {
        for (k,v) in parts { if k in slots { block[#strong(v + ":") #slots.at(k)] } }
      } else {slots.abstract}
    })
  }
  if g("associate_editor")!="" { block(text(size:9pt)[#strong[JAIR Associate Editor:] #g("associate_editor")]) }
  if authors.len()>0 {
    let notes=authors.map(a=>{
      let m=a.at("email",default:"")
      let u=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup().join("; ")
      if m!="" or u!=none and u!=""{[#a.name#if m!=""{[, #link("mailto:"+m,m)]}#if u!=none and u!=""{[, #u]}]}
    }).filter(v=>v!=none)
    if authors.any(a=>a.at("corresponding",default:false)) or notes.len()>0 or "author-notes" in slots {
      block(above:8pt,below:7pt,{
        set text(size:8pt);set par(first-line-indent:0pt)
        if authors.any(a=>a.at("corresponding",default:false)) { block[#super("*") Corresponding Author.] }
        if notes.len()>0 { [Authors’ Contact Information: #notes.join("; ").] }
        slots.at("author-notes",default:[])
      })
    }
  }
  {
    set par.line(numbering:i=>text(size:7pt,str(i)),number-margin:left,number-clearance:8pt)
    show figure: set par.line(numbering:none)
    slots.body
    if not meta.is_blind {
      for (k,v) in (("acknowledgements","Acknowledgments"),("author-contributions","Author Contributions"),("funding","Funding"),("competing-interests","Competing Interests")) {
        if k in slots { heading(numbering:none,v);slots.at(k) }
      }
    }
    if (slots.at("bibliography",default:none) not in (none,[],[ ])) { heading(numbering:none)[References];render-bib(slots.bibliography,size:9pt,leading:2pt,entry-spacing:2pt) }
    if "appendix" in slots {
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: [Appendix])
      heading(numbering: none)[Appendix]
      slots.appendix
    }
  }
  let check=if meta.is_blind{g("blind_checklist_pdf")}else{g("checklist_pdf")}
  if check!="" {
    pagebreak(weak:true)
    oni-embed-pdf-pages(check,pages:range(1,int(meta.at("checklist_page_count",default:1))+1))
  } else if "reproducibility-checklist" in slots {
    pagebreak(weak:true)
    heading(numbering:none)[Reproducibility Checklist for JAIR]
    slots.at("reproducibility-checklist")
  }
}
