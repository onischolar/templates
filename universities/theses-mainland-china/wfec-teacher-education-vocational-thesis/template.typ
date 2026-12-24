#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:none)
  let get(k)=if m(k)==none{""}else{m(k)}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in ([],none)
  let blind=m("is_blind")==true
  let author=if blind{""}else if get("student_name")!=""{get("student_name")}else{get("author")}
  let song=(..latin-serif,..zh-serif)
  let body-gap=3.6pt
  let no(c)={set par(first-line-indent:0pt,justify:false);c}
  let mid(c)=align(center,no(c))
  let tx(n,f,c,b:false)=text(size:n,font:f,weight:if b{"bold"}else{"regular"},c)
  let title=[#get("title")#if get("subtitle")!=""{linebreak();get("subtitle")}]
  set document(title:get("title"),author:if author==""{()}else{(author,)})
  set text(size:12pt,font:song,lang:"zh",top-edge:.91em,bottom-edge:-.09em)
  set par(first-line-indent:(amount:24pt,all:true),leading:body-gap,spacing:body-gap,justify:true)
  set page(paper:"a4",margin:(x:28mm,y:24mm),header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #set par(leading:9pt,spacing:9pt,first-line-indent:0pt,justify:false)
      #v(45pt)
      #mid(tx(16pt,zh-sans,title))
      #v(55pt,weak:true)
      #align(center,block(width:80%,grid(columns:(auto,1fr),column-gutter:10pt,row-gutter:18pt,align:(right+top,left+top),
        ..(("学　　校","潍坊工程职业学院"),("专　　业",get("major")),("班　　级",get("class_name")),
           ("学　　号",get("student_id")),("姓　　名",author),("指导教师",get("supervisor"))).map(
          ((label,value))=>([#label：],no([#value]))
        ).flatten()
      )))
      #v(45pt,weak:true)
      #align(right,[潍坊工程职业学院教师教育学院])
      #align(right,[#if get("completion_date")==""{[20　年　月　日]}else{get("completion_date")}])
    ]
  }
  set page(footer:context{mid(tx(10.5pt,latin-serif,str(counter(page).get().first())))})
  counter(page).update(1)
  mid(tx(16pt,zh-sans,title))
  if author!=""{
    v(8pt,weak:true)
    mid(tx(12pt,zh-kai,[#author]))
    if get("class_name")!=""{mid(tx(12pt,zh-kai,[（#get("class_name")）]))}
  }
  if has("abstract"){
    v(10pt,weak:true)
    block(width:100%)[#no([#text(weight:"bold")[摘要：]#s("abstract")])]
  }
  if get("keywords")!=""{
    block(width:100%)[#no([#text(weight:"bold")[关键词：]#get("keywords").replace(regex("[,，；;] *"),"；")])]
  }
  let hp(..h)={let n=h.pos();if n.len()==1{numbering("一、",n.first())}else if n.len()==2{numbering("（一）",n.last())}else if n.len()==3{numbering("1．",n.last())}else{numbering("（1）",n.last())}}
  set heading(numbering:hp,supplement:none)
  show heading:it=>context{block(width:100%,sticky:true,above:body-gap,below:body-gap,no(tx(12pt,song,
    (if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))+h(.3em)})+it.body,b:it.level==1)))}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  s("body")
  if has("acknowledgements") and not blind{
    heading(numbering:none,[致谢])
    s("acknowledgements")
  }
  if has("bibliography"){
    heading(numbering:none,[参考文献])
    no(render-bib(s("bibliography"),hanging-indent:2em,leading:body-gap,entry-spacing:body-gap))
  }
  if has("appendix"){
    heading(numbering:none,[附录])
    s("appendix")
  }
}
