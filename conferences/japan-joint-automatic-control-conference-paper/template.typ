#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind {()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let presenter=g("presenter_index",d:1)
  let org(a,english:false)=units(a).map(u=>if english {u.at("name_en",default:"")}else{u.name}).filter(has).join(", ")
  let person(a,english:false)=if english {a.at("name_en",default:"")}else{a.name}
  let en-authors=authors.filter(a=>has(person(a,english:true)))
  let ab=if has(s("abstract-en")){s("abstract-en")}else{s("abstract")}
  set document(title:meta.title,author:authors.map(a=>a.name))

  let english-mode=g("paper_language",d:"ja")=="en"
  set page(paper:"a4",margin:(top:20mm,bottom:27mm,left:20mm,right:20mm),columns:2,numbering:none)
  set columns(gutter:6mm)
  set text(font:if english-mode{latin-serif}else{latin-text+cjk-faces.ja.serif},size:10pt,lang:if english-mode{"en"}else{"ja"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:3pt,spacing:3pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:if english-mode{latin-serif}else{latin-text+cjk-faces.ja.sans},size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:11pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:11pt,below:4pt,sticky:true)

  set figure(gap:4pt)
  set figure.caption(separator:[: ])
  show figure:set block(above:5pt,below:5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)

  let byline(english:false)={
    let aa=if english and not english-mode{en-authors}else{authors}
    let groups=aa.map(a=>org(a,english:english and not english-mode)).dedup()
    groups.map(o=>{
      let aa1=aa.filter(a=>org(a,english:english and not english-mode)==o)
      let nn=aa1.map(a=>{
        let n=authors.position(x=>x.name==a.name)+1
        [#if n==presenter{if english{text("*")}else{[○]}}#person(a,english:english and not english-mode)]
      }).join(if english{[, ]}else{[　]})
      [#nn#if has(o){if english{[ (#o)]}else{[（#o）]}}]
    }).join(if english{[ and ]}else{[　]})
  }
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,{
      text(size:16pt,weight:"bold",meta.title)
      if authors.len()>0{v(4pt);text(size:12pt,byline(english:english-mode))}
      if not english-mode and has(g("title_en")){v(7pt);text(font:latin-serif,size:12pt,weight:"bold",g("title_en"))}
      if not english-mode and en-authors.len()>0{v(4pt);text(font:latin-serif,size:12pt,byline(english:true))}
    })
    if has(ab){v(7pt);set text(font:latin-serif,size:10pt);block(inset:(left:6mm,right:6mm),[ *Abstract:* #ab ])}
    let key=if meta.keywords_en_list.len()>0 {meta.keywords_en_list}else{meta.keywords_list}
    if key.len()>0{v(5pt);block(inset:(left:6mm,right:6mm),text(font:latin-serif,size:10pt,[*Keywords:* #key.join(", ")]))}
    v(8pt)
  })

  slots.body
  if has(s("acknowledgements")){heading(numbering:none,if english-mode{[Acknowledgments]}else{[謝辞]});s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,if english-mode{[References]}else{[参考文献]})
    if has(s("bibliography")) {render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt)}
    else if has(s("bib_manual")) {render-bib(s("bib_manual"),size:10pt,leading:3pt,entry-spacing:3pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:if english-mode{[Appendix]}else{[付録]})
    s("appendix")
  }
}

