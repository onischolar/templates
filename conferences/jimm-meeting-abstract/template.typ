#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let jp=meta.lang_code!="en"
  let authors=if meta.is_blind {()} else {meta.authors}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let idx(z)=str(orgs.position(u=>u.name==z)+1)
  let speaker=g("presenter-index",d:"1")
  let student-status=g("student-status").split(",")
  let speaker-index=if speaker.match(regex("^[1-9][0-9]*$"))!=none{int(speaker)-1}else{0}
  let japanese-serif=("MS Mincho",)+latin-text+cjk-faces.ja.serif
  let japanese-sans=("MS Gothic",)+latin-text+cjk-faces.ja.sans
  let roman=("Times New Roman",)+latin-serif
  let bodyface=if jp{("Century",)+japanese-serif}else{roman}
  let orgline(en:false)={
    let o=if en{orgs.filter(u=>has(u.at("name_en",default:"")))}else{orgs}
    o.map(u=>[#if en{u.name_en}else{u.name}#super(idx(u.name))]).join([, ])
  }
  let names(en:false)=authors.enumerate().filter(((i,a))=>not en or has(a.at("name_en",default:""))).map(((i,a))=>{
    let nm=if en{a.name_en}else{a.name}
    let status=student-status.at(i,default:"")
    let marks=units(a).map(u=>idx(u.name)).dedup().join(",")
    [#if i==speaker-index{[○]}#nm#if has(status){[(#status)]}#if has(marks){super(marks)}]
  }).join([, ])
  let byline(en:false)={
    let ol=orgline(en:en)
    let nl=names(en:en)
    if has(ol) or has(nl){
      block(width:100%,below:9pt,align(right,text(font:if en or not jp{roman}else{japanese-sans},size:10pt,weight:"bold",[#ol#if has(ol) and has(nl){h(1em)}#nl])))
    }
  }
  let title(t,en:false)=if has(t){
    block(width:100%,below:3pt,align(center,text(font:if en{roman}else{japanese-sans},weight:"bold",size:14pt,t)))
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:19mm,y:25.4mm),numbering:none)
  set text(font:bodyface,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:4pt,spacing:4pt,justify:true)
  if jp{
    title(meta.title)
    title(g("title_en"),en:true)
    if not meta.is_blind{
      v(5pt)
      byline()
      if authors.any(a=>has(a.at("name_en",default:""))){byline(en:true)}
    }
  }else{
    title(g("title-ja"))
    title(meta.title,en:true)
    if not meta.is_blind{v(5pt);byline()}
  }
  v(6pt)
  set heading(numbering:none)
  show heading:it=>context block(width:100%,sticky:true,above:5pt,below:3pt,{
    set par(first-line-indent:0pt,justify:false)
    let num=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    text(font:bodyface,size:10.5pt,[#num#if has(num){h(.4em)}#if jp{[【#it.body】]}else{it.body}])
  })
  set figure(gap:4pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  if has(s("abstract")){s("abstract");parbreak()}
  s("body")
  if not meta.is_blind and has(s("acknowledgements")){block(above:6pt,s("acknowledgements"))}
  if has(s("bibliography")){
    block(above:6pt,below:4pt,sticky:true,text(size:10.5pt,if jp{[【参考文献】]}else{[References]}))
    render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt,hanging-indent:12pt)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
}
