#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let authors=if meta.is_blind {()} else {meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let head=context {
    let p=counter(page).get().first()
    if p>1 {
      grid(columns:(auto,1fr,auto),align:(left,center,right),
        if calc.even(p){text(size:8pt,str(p))}else{[]},
        text(size:8pt,meta.at("short_title",default:"")),
        if calc.odd(p){text(size:8pt,str(p))}else{[]})
      align(right,text(size:7pt)[Article submitted to Mathematics of Operations Research])
    }
  }
  set page(paper:"us-letter",margin:1in,header:head,header-ascent:75%,
    footer:context{if counter(page).get().first()==1 { align(center,text(size:8pt)[1]) }})
  set text(font:latin-serif,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:5.5pt,spacing:5.5pt,first-line-indent:(amount:11pt,all:false),justify:true)
  set heading(numbering:"1.1.")
  show heading: set block(sticky:true,above:11pt,below:4pt)
  show heading: set text(size:11pt,weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(style:"italic",weight:"regular")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set align(center)
  show figure.caption: set text(size:10pt)
  set figure.caption(separator:[. ])
  set table(inset:(x:2pt,y:3pt))
  show table: set text(size:9.5pt)
  set math.equation(numbering:"(1)")
  show regex("[!-~]{55,}"): s=>s.text.clusters().chunks(10).map(x=>x.join("")).join(sym.zws)
  let part(k,title)=if k in slots {heading(numbering:none,title);slots.at(k)}
  block(above:0pt,below:12pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    align(right,block(text(size:12pt,weight:"bold")[MATHEMATICS OF OPERATIONS RESEARCH]))
    align(left,block(text(size:7pt,link("https://pubsonline.informs.org/journal/moor"))))
    line(length:100%,stroke:.45pt)
    v(4pt)
    grid(columns:(1fr,auto),[Submitted to #emph[Mathematics of Operations Research]],text(size:7pt)[ISSN 0364-765X, EISSN 1526-5471])
  })
  align(left,block(sticky:true,below:11pt,text(size:19.9pt,weight:"bold",meta.title)))
  if meta.is_blind { block(below:10pt,text(size:11pt)[(Authors’ names are not included for peer review)]) }
  if authors.len()>0 {
    align(left,{
      set par(first-line-indent:0pt)
      for a in authors {
        let u=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup().join("; ")
        let m=a.at("email",default:"")
        block(below:5pt)[#a.name#if u!="" {linebreak();text(size:10pt,u)}#if m!="" {linebreak();text(size:9pt,link("mailto:"+m,m))}]
      }
    })
  }
  if "abstract" in slots or meta.keywords_list.len()>0 {
    block(inset:(left:153pt),above:10pt,below:12pt,{
      set text(size:10pt);set par(first-line-indent:0pt)
      if "abstract" in slots {block(below:6pt)[#strong[Abstract.] #slots.abstract]}
      if meta.keywords_list.len()>0 { block[#strong[Key words:] #meta.keywords_list.join("; ")] }
    })
  }
  slots.body
  part("ai-disclosure",[Use of Generative AI])
  if not meta.is_blind {
    part("acknowledgements",[Acknowledgments])
    part("author-contributions",[Author Contributions])
    part("funding",[Funding])
    part("competing-interests",[Competing Interests])
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:10pt,leading:5pt,entry-spacing:5pt)
  }
  part("appendix",[Appendix])
  if "electronic-companion" in slots {
    pagebreak(weak:true)
    set heading(numbering:"EC.1.")
    align(center,block(below:12pt,strong[Electronic Companion to #meta.title]))
    slots.at("electronic-companion")
  }
}
