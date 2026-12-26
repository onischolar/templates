#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let person=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let title=m("title")
  let genre=m("degree_type",d:"Dissertation")
  let degree=m("degree",d:"Doctor of Philosophy")
  let dept=m("department")
  let month=m("graduation_month",d:"May")
  let year=m("graduation_year")
  let date=if has(year){month+", "+year}else{""}
  let advisor=if named{m("advisor")}else{""}
  let committee=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let family=if m("typeface",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let numbered=m("heading_style",d:"Decimal sections")=="Decimal sections"
  let front-toc=m("preliminary_toc",d:false)
  let active=("abstract","dedication","acknowledgements","symbols","abbreviations","preface","body","bibliography","appendix","vita").any(k=>has(s(k)))
  let fresh()=pagebreak(weak:true)
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let level(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let caps(x)=if x.has("text"){upper(x.text)}else if x.has("children"){x.children.map(caps).join()}else if x.func()==emph{emph(caps(x.body))}else if x.func()==strong{strong(caps(x.body))}else{upper(x)}
  let make-head(x,num,sup,body)={
    let tag=x.at("label",default:none)
    let changed=heading(level:level(x),numbering:num,outlined:true,bookmarked:true,supplement:sup,body)
    if tag==none{changed}else{[#changed#tag]}
  }
  let chapter-numbers(..ns)={
    let v=ns.pos()
    if v.len()==1{[CHAPTER #v.first():]}else{numbering("1.1",..v)}
  }
  let appendix-numbers(..ns)={
    let v=ns.pos()
    if v.len()==1{[APPENDIX #numbering("A",v.first()):]}else{numbering("A.1",..v)}
  }
  set document(title:if has(title){title}else{"Thesis"},author:if has(person){(person,)}else{()})
  set page(paper:"us-letter",margin:1in,numbering:"i",header:none,footer:folio("i"),footer-descent:6pt)
  set text(font:family,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  show link:set text(fill:black)
  let front-title(x,list:false,kind:[Front matter],size:12pt)={
    set heading(numbering:none,outlined:list,bookmarked:true,supplement:kind)
    show heading:set text(size:size,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:10.9pt,spacing:10.9pt)
    show heading:set block(above:0pt,below:15.6pt,sticky:true)
    align(center,heading(x))
  }
  if has(s("abstract")){
    {
      set par(first-line-indent:0pt,leading:10.9pt,spacing:10.9pt)
      align(center,{
        if has(title){title}
        if has(person){linebreak();[By];linebreak();person}
        if has(date){linebreak();date}
      })
      v(22.9pt)
      if has(advisor){[Director of #genre: #advisor];if has(dept){linebreak()}}
      if has(dept){[Major Department: #dept]}
    }
    v(22.9pt)
    front-title([ABSTRACT])
    {
      set par(first-line-indent:0pt,spacing:22pt)
      s("abstract")
    }
    fresh()
  }
  {
    set par(first-line-indent:0pt,leading:10.9pt,spacing:10.9pt)
    align(center,{
      if front-toc and has(title){
        set heading(numbering:none,outlined:true,bookmarked:true,supplement:[Front matter])
        show heading:h=>block(width:100%,above:0pt,below:0pt,align(center,text(size:12pt,weight:"regular",title)))
        heading([TITLE PAGE])
      }else if has(title){title}
      v(34pt)
      [A #genre]
      linebreak()
      if has(dept){
        if dept.starts-with("Department of "){[Presented to the Faculty of the #dept]}else{[Presented to the Faculty of the Department of #dept]}
        linebreak()
      }
      [East Carolina University]
      v(22pt)
      [In Partial Fulfillment of the Requirements for the Degree]
      linebreak()
      degree
      if has(person){v(34pt);[By];linebreak();person}
      if has(date){linebreak();date}
      if has(advisor) or committee.len()>0{
        v(52pt)
        {
          set par(first-line-indent:0pt,leading:2.9pt,spacing:2.9pt)
          if has(advisor){[Director of #genre: #advisor];linebreak()}
          if committee.len()>0{
            [#genre Committee Members:]
            for mem in committee{linebreak();mem}
          }
        }
      }
    })
  }
  if active{
    if named and (has(person) or has(year)){
      fresh()
      align(center+horizon,{
        set par(first-line-indent:0pt)
        let notice=if has(person) and has(year){[©#person, #year]}else if has(person){[©#person]}else{[©#year]}
        if front-toc{
          set heading(numbering:none,outlined:true,bookmarked:true,supplement:[Front matter])
          show heading:h=>block(width:100%,above:0pt,below:0pt,align(center,text(size:12pt,weight:"regular",notice)))
          heading([COPYRIGHT PAGE])
        }else{notice}
      })
    }
    for (k,x) in (("dedication",[DEDICATION]),("acknowledgements",[ACKNOWLEDGEMENTS])){
      if named and has(s(k)){
        fresh()
        front-title(x,list:front-toc)
        s(k)
      }
    }
    let list-style(x,figures:false)={
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      show outline.entry:it=>block(above:15.6pt,below:15.6pt,link(it.element.location(),it.indented(
        if figures{[#counter(figure.where(kind:it.element.kind)).at(it.element.location()).first().]}else{it.prefix()},
        [#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]
      )))
      x
    }
    if seq(s("body")).any(x=>level(x)>0) or ("bibliography","appendix","preface","symbols","abbreviations","vita").any(k=>has(s(k))){
      fresh()
      front-title([Table of Contents],size:16pt)
      list-style(outline(title:none,target:heading.where(outlined:true),indent:12pt))
    }
    context{
      for (kind,x) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
        if query(figure.where(kind:kind,outlined:true)).len()>0{
          fresh()
          front-title(x,list:true)
          list-style(outline(title:none,target:figure.where(kind:kind,outlined:true),indent:18pt),figures:true)
        }
      }
    }
    for (k,x) in (("symbols",[LIST OF SYMBOLS]),("abbreviations",[LIST OF ABBREVIATIONS]),("preface",[PREFACE])){
      if has(s(k)){
        fresh()
        front-title(x,list:true)
        s(k)
      }
    }
    if ("body","bibliography","appendix","vita").any(k=>has(s(k))){
      set page(numbering:"1",footer:folio("1"))
      counter(page).update(1)
      fresh()
      set heading(numbering:chapter-numbers,outlined:true,supplement:[Section])
      show heading:set text(size:12pt,weight:"bold")
      show heading:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      show heading:set block(above:29.4pt,below:15.6pt,sticky:true)
      show figure:set block(above:15.6pt,below:15.6pt)
      set figure(numbering:"1",gap:7pt)
      set math.equation(numbering:"(1)")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:set align(left)
      show figure.caption:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      show figure.caption:set block(width:100%,sticky:true)
      show table.cell:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      set table(align:left+top,inset:(x:5pt,y:4pt))
      set footnote.entry(gap:2.4pt)
      show footnote.entry:set text(size:12pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      show quote.where(block:true):set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
      counter(heading).update(0)
      for x in seq(s("body")){
        if level(x)==1{
          fresh()
          show heading.where(level:1):h=>block(width:100%,above:0pt,below:15.6pt,sticky:true,align(center,h))
          make-head(x,chapter-numbers,[Chapter],caps(x.body))
        }else if level(x)>1 and not numbered{
          make-head(x,none,[Section],x.body)
        }else{x}
      }
      if has(s("bibliography")){
        fresh()
        front-title(m("references_title",d:"REFERENCES"),list:true,kind:[End matter])
        let double=m("reference_spacing",d:"Single within entries")=="Double throughout"
        render-bib(s("bibliography"),size:12pt,leading:if double{15.6pt}else{2.4pt},entry-spacing:15.6pt,hanging-indent:.5in)
      }
      if has(s("appendix")){
        fresh()
        let app=seq(s("appendix"))
        let count=app.filter(x=>level(x)==1).len()
        counter(heading).update(0)
        set heading(numbering:if count>1{appendix-numbers}else{none},supplement:[Appendix])
        let single-appendix=m("appendix_spacing",d:"Double")=="Single"
        set par(leading:if single-appendix{2.4pt}else{15.6pt},spacing:if single-appendix{2.4pt}else{15.6pt})
        if count==0{front-title([APPENDIX],list:true,kind:[Appendix])}
        for x in app{
          if level(x)==1{
            fresh()
            show heading.where(level:1):h=>block(width:100%,above:0pt,below:15.6pt,sticky:true,align(center,h))
            make-head(x,if count>1{appendix-numbers}else{none},[Appendix],if count>1{caps(x.body)}else{[APPENDIX: #caps(x.body)]})
          }else if level(x)>1 and (count==1 or not numbered){
            make-head(x,none,[Appendix],x.body)
          }else{x}
        }
      }
      if named and has(s("vita")){
        fresh()
        front-title([BIOGRAPHICAL SKETCH],list:true,kind:[End matter])
        s("vita")
      }
    }
  }
}
