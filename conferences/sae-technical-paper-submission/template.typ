#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,"",[],[ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:authors.map(a=>a.name))
  let sec(k,title) = {
    if has(s(k)) {
      heading(level:1, numbering:none, outlined:false,title)
      s(k)
    }
  }
  let bib(size:10pt,lead:3pt) = {
    if has(s("bibliography")) {
      heading(level:1,numbering:none,outlined:false)[References]
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.5em)
    }
  }

  let actual=g("author_mode",d:"named")=="final"
  let author-list=if actual or meta.is_blind{()}else{meta.authors}
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:author-list.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:36pt,y:36pt),columns:2,footer:none)
  set columns(gutter:36pt)

  set text(font:latin-serif,size:9pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:0pt,leading:2.3pt,spacing:12pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:9pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:11pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"bold",style:"normal")
  show heading.where(level:4):set text(size:9pt,weight:"bold",style:"italic")
  show heading:set block(above:10pt,below:7pt)
  show figure.caption:set text(size:8pt,fill:rgb("#01a0e9"))
  show table:set text(size:8pt)
  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:4pt,justify:false)
    if has(g("paper_number")){block(width:100%,align(right,strong(g("paper_number"))))}
    if has(meta.title){block(width:100%,below:17pt,align(right,text(size:15pt,weight:"bold",meta.title)))}
    if author-list.len()>0{
      for a in author-list{
        block(width:100%,below:3pt,align(right,text(size:12pt,weight:"bold",a.name)))
        for u in affiliations(a){block(width:100%,below:3pt,align(right,text(size:10pt,u)))}
      }
    }
    if not meta.is_blind and has(g("copyright_line")){block(above:9pt,below:15pt,text(size:8pt,g("copyright_line")))}
  })
  if has(meta.title) or has(g("paper_number")) or author-list.len()>0{place(top,scope:"parent",float:true,clearance:8pt,front)}
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(above:5pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  slots.body
  sec("conclusions",[Conclusions])
  bib(size:9pt,lead:3pt)
  if not meta.is_blind{
    sec("contact-information",[Contact Information])
    sec("acknowledgements",[Acknowledgments])
    sec("funding",[Funding])
    sec("author-contributions",[Author Contributions])
    sec("competing-interests",[Competing Interests])
  }
  sec("definitions",[Definitions/Abbreviations])
  if has(s("appendix")){
    // SAE §2, Table 1: appendices are single-column with independent A/B figure, table and equation series.
    set page(columns:1)
    counter(heading).update(0)
    set heading(numbering:none)
    show heading.where(level:1):set heading(numbering:"A",supplement:[Appendix])
    let appendix-number(n) = [#numbering("A",counter(heading).get().first())#n]
    show figure.where(kind:image):set figure(numbering:appendix-number)
    show figure.where(kind:table):set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())#n)])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context [Appendix #counter(heading).display("A"): #h.body]
    }
    s("appendix")
  }
}
