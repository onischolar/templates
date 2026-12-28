#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind {()} else {meta.authors}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))

  let jpface=("MS Gothic",)+latin-text+cjk-faces.ja.sans
  let face=if meta.lang_code=="en" {("Arial",)+latin-sans} else {jpface}
  let presenter=g("presenter-index",d:"1")
  let show-presenter=g("presenter-address")
  let idx=if presenter.match(regex("^[1-9][0-9]*$"))!=none {int(presenter)-1} else {0}
  let groups=authors.enumerate().map(((i,a))=>units(a).map(z=>z.name).join("・")).dedup()
  let names=groups.map(u=>{
    let same=authors.enumerate().filter(((i,a))=>units(a).map(z=>z.name).join("・")==u)
    [#if has(u){[#u #h(.25em)]}#same.map(((i,a))=>if i==idx{underline(a.name)}else{a.name}).join([、])]
  }).join([；])
  set page(paper:"a4",margin:(top:30mm,bottom:30mm,x:20mm),numbering:none)
  set text(font:face,size:9pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:(amount:1em,all:true),justify:true)
  let title-row(t)=if has(t) {block(width:100%,above:0pt,below:2pt,align(center,text(size:16pt,t)))}
  title-row(meta.title)
  if has(g("subtitle")){title-row(g("subtitle"))}
  let en=g("title_en")
  if has(en){title-row(text(font:("Arial",)+latin-sans,lang:"en",en))}
  if has(g("subtitle_en")){title-row(text(font:("Arial",)+latin-sans,lang:"en",g("subtitle_en")))}
  if authors.len()>0{block(width:100%,above:6pt,below:9pt,align(right,text(size:9pt,names)))}
  if not meta.is_blind and has(show-presenter) {
    place(bottom,float:true,block(width:100%,stroke:(top:.4pt),inset:(top:3pt),
      text(font:("Arial",)+latin-sans,lang:"en",size:9pt,show-presenter)))
  }
  set heading(numbering:"1.1")
  show heading:set text(font:face,size:9pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:7pt,below:4pt,sticky:true)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:("Arial",)+latin-sans,size:8pt,lang:"en")
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure:set block(above:7pt,below:7pt)
  if has(s("abstract")){s("abstract");parbreak()}
  s("body")
  if not meta.is_blind and has(s("acknowledgements")){block(above:5pt,s("acknowledgements"))}
  if has(s("bibliography")) {
    block(sticky:true,above:6pt,below:4pt,text(size:8pt,if meta.lang_code=="en"{[References]}else{[参考文献]}))
    render-bib(s("bibliography"),size:8pt,leading:3pt,entry-spacing:3pt,hanging-indent:12pt)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
}

