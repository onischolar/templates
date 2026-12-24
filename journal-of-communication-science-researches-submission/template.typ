#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[])
  let tr=g("manuscript_language")=="tr"
  let aa=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,footer:context align(center,text(font:latin-serif,size:9pt,counter(page).display("1"))))
  set text(font:latin-serif,size:11pt,lang:if tr{"tr"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.15pt,spacing:1.15pt)
  let row(v,n:11pt,a:left,above:0pt,below:0pt,hold:false,j:false)=block(width:100%,above:above,below:below,sticky:hold,{
    set par(first-line-indent:0pt,justify:j,leading:1.15pt,spacing:1.15pt)
    align(a,text(size:n,v))
  })
  row([Journal of Communication Science Researches #h(.5em) · #h(.5em) E-ISSN: 2757-8496],n:9pt,a:center,below:9pt)
  row(strong(meta.title),n:14pt,a:center,below:6pt,hold:true)
  if ok(g("second_title")){
    row(text(lang:if tr{"en"}else{"tr"},strong(g("second_title"))),n:14pt,a:center,below:6pt,hold:true)
  }
  if aa.len()>0{
    let unit(u)=if not tr and ok(u.at("name_en",default:"")){u.name_en}else{u.name}
    let mapped=aa.map(a=>a.affiliation_list.map(unit).filter(ok).dedup())
    let field(k,i)={
      let parts=g(k).split("|")
      parts.at(i,default:"").replace(regex("^\\s+|\\s+$"),"")
    }
    for (i,a) in aa.enumerate(){
      row(a.name,a:center,hold:true)
      let personal=(
        field("author_roles",i),
        mapped.at(i).join("; "),
        a.at("email",default:field("author_emails",i)),
      ).filter(ok)
      if personal.len()>0{row(text(font:latin-sans,personal.join(" · ")),a:center,below:4pt)}
    }
  }
  let abstract-box(label,content,kw-label,kw,language)={
    if ok(content){
      row(strong(label),above:9pt,below:2pt,hold:true)
      row(text(lang:language,content),j:true,below:4pt)
    }
    if ok(kw){row([#strong(kw-label) #text(lang:language,kw)],below:5pt)}
  }
  let main-kw=meta.keywords_list.join(", ")
  if tr{
    abstract-box([Öz],s("abstract"),[Anahtar Kelimeler:],main-kw,"tr")
    abstract-box([Abstract],g("second_abstract"),[Keywords:],g("second_keywords"),"en")
  }else{
    abstract-box([Abstract],s("abstract"),[Keywords:],main-kw,"en")
    abstract-box([Öz],g("second_abstract"),[Anahtar Kelimeler:],g("second_keywords"),"tr")
  }
  set heading(numbering:none)
  show heading:h=>row(strong(if h.level==1{upper(h.body)}else{h.body}),above:9pt,below:3pt,hold:true)
  show quote.where(block:true):q=>block(width:100%,inset:(left:.5in),above:6pt,below:6pt,q.body)
  set math.equation(numbering:"(1)")
  set figure(numbering:"1")
  show figure.where(kind:table):set figure(supplement:if tr{[Tablo]}else{[Table]})
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:11pt,below:11pt)
  show figure.caption:c=>context row([#strong([#c.supplement #c.counter.display(c.numbering).]) #if c.kind==image{emph(c.body)}else{c.body}],a:center,above:4pt,below:4pt,hold:c.kind==table)
  show table:set table(stroke:none,inset:4pt)
  show table.cell:set align(left+top)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:1.15pt)
  show table.cell.where(y:0):set align(center+top)
  show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
  if ok(s("body")){s("body")}
  if not meta.is_blind and ok(s("acknowledgements")){
    heading(level:1,if tr{[Teşekkür]}else{[Acknowledgements]})
    s("acknowledgements")
  }
  if not meta.is_blind and ok(g("ethics")){
    heading(level:1,if tr{[Etik Kurul İzni]}else{[Ethics Committee Permission]})
    g("ethics")
  }
  if ok(s("bibliography")){
    heading(level:1,if tr{[Kaynakça]}else{[References]})
    render-bib(s("bibliography"),size:11pt,leading:1.15pt,hanging-indent:.5in,entry-spacing:1.15pt)
  }
  if ok(s("appendix")){s("appendix")}
}
