#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[])
  let aa=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,footer:context grid(columns:(1fr,auto),align:(left,right),text(font:latin-serif,size:11pt)[Yönetim ve Ekonomi Araştırmaları Dergisi],text(font:latin-serif,size:11pt,counter(page).display("1"))))
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1cm,all:true),leading:8pt,spacing:14pt)
  let row(v,n:11pt,a:left,above:0pt,below:0pt,held:false,j:false,x:0pt)=block(width:100%,inset:(left:x),above:above,below:below,sticky:held,{
    set par(justify:j,first-line-indent:0pt,leading:8pt,spacing:8pt)
    align(a,text(size:n,v))
  })
  let caps(v)=row(strong(upper(v)),a:center,above:6pt,below:6pt,held:true)
  caps(meta.title)
  if aa.len()>0{
    let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
    let val(k,i)=g(k).split("|").at(i,default:"").replace(regex("^\\s+|\\s+$"),"")
    set footnote(numbering:n=>range(0,n).map(_=>"*").join(""))
    show footnote.entry:set text(size:9pt)
    for (i,a) in aa.enumerate(){
      let mail=a.at("email",default:val("author_emails",i))
      let id=a.at("orcid",default:val("orcids",i))
      let uri=if id.starts-with("https://orcid.org/"){id}else{"https://orcid.org/"+id}
      let affiliation=a.affiliation_list.map(unit).filter(ok).dedup().join("; ")
      let info=(
        affiliation,
        if ok(mail){link("mailto:"+mail,mail)}else{[]},
        if ok(id){[ORCID: #link(uri,uri)]}else{[]},
      ).filter(ok)
      row([#strong(a.name)#if info.len()>0{footnote(info.join([, ]))}],a:right,above:6pt,below:6pt,held:true)
    }
  }
  let abstract-box(label,body,kw-label,kw,jel-label)={
    if ok(body){caps(label);block(width:100%,below:6pt,{set par(justify:true,first-line-indent:(amount:1cm,all:true),leading:8pt,spacing:8pt);emph(body)})}
    if ok(kw){row([#strong(kw-label) #emph(kw)],below:6pt)}
    if ok(g("jel")){row([#strong(jel-label) #emph(g("jel"))],below:6pt)}
  }
  abstract-box([Abstract],s("abstract"),[Keywords:],meta.keywords_list.join(", "),[JEL Codes:])
  if ok(g("turkish_title")){caps(text(lang:"tr",g("turkish_title").replace("i","İ")))}
  if ok(g("turkish_title")) or ok(g("turkish_abstract")){
    abstract-box([Özet],if ok(g("turkish_abstract")){text(lang:"tr",g("turkish_abstract"))}else{none},[Anahtar Kelimeler:],g("turkish_keywords"),[JEL Kodları:])
  }
  set heading(numbering:"1.1.")
  show heading:head=>context {
    let num=if head.level<=4 and head.numbering!=none{[ #counter(heading).display(head.numbering) #h(.35em)]}else{[]}
    let name=if head.level==1{upper(head.body)}else{head.body}
    row(strong(if head.level>4{emph(name)}else{[#num#name]}),above:6pt,below:6pt,held:true,x:if head.level>1{1cm}else{0pt})
  }
  set math.equation(numbering:"(1)",number-align:right+horizon)
  set figure(numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:"graph"):set figure(supplement:[Graph])
  show figure.where(kind:"graph"):set figure.caption(position:top)
  show figure.where(kind:"graph"):set block(above:12pt,below:12pt)
  show figure.caption:c=>context row(strong([#c.supplement #c.counter.display(c.numbering). #c.body]),a:center,above:6pt,below:6pt,held:c.kind==table)
  show table:set table(stroke:none,inset:4pt)
  show table.cell:set align(left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:5pt)
  show table.cell.where(y:0):set align(center+top)
  show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
  show figure:f=>{
    show block.where(above:.35em):b=>row(b.body,n:9pt,above:3pt,below:6pt)
    f
  }
  if ok(s("body")){s("body")}
  if not meta.is_blind and ok(s("acknowledgements")){
    heading(level:1,numbering:none)[Acknowledgements]
    s("acknowledgements")
  }
  if ok(s("bibliography")) or ok(s("bib_manual")){
    heading(level:1,numbering:none)[References]
    if ok(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:8pt,hanging-indent:.5in,entry-spacing:14pt)}else{s("bib_manual")}
  }
  if ok(s("appendix")){s("appendix")}
}
