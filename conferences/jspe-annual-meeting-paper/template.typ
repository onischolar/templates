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

  set page(paper:"a4",margin:(top:22mm,bottom:22mm,left:19mm,right:19mm),columns:2,numbering:none)
  set columns(gutter:6mm)
  set text(font:("MS Mincho",)+latin-text+cjk-faces.ja.serif,size:8pt,lang:"ja",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:("MS Gothic",)+latin-text+cjk-faces.ja.sans,size:8pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:7pt,below:4pt,sticky:true)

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

  let line-authors(english:false)={
    let aa=if english{en-authors}else{authors}
    aa.map(a=>{
      let n=authors.position(x=>x.name==a.name)+1
      [#if has(org(a,english:english)){[#org(a,english:english) ]}#if n==presenter{[○]}#person(a,english:english)]
    }).join([，])
  }
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,{
      v(12.5pt)
      text(size:10pt,meta.title)
      if has(g("title_en")){parbreak();text(font:latin-serif,size:10pt,g("title_en"))}
      if authors.len()>0{v(12.5pt);line-authors()}
      if en-authors.len()>0{parbreak();text(font:latin-serif,line-authors(english:true))}
      v(12.5pt)
    })
  })
  if has(ab){ab;parbreak()}

  slots.body
  if has(s("acknowledgements")){heading(numbering:none)[謝辞];s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[参考文献]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:8pt,leading:3pt,entry-spacing:3pt)}
    else if has(s("bib_manual")) {render-bib(s("bib_manual"),size:8pt,leading:3pt,entry-spacing:3pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[付録])
    s("appendix")
  }
}

