#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:none)
  let g(k)=if m(k)==none{""}else{m(k)}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in ([],none)
  let blind=m("is_blind")==true
  let author=if blind{""}else if g("student_name")!=""{g("student_name")}else{g("author")}
  let song=(..latin-serif,..zh-serif)
  let no(c)={set par(first-line-indent:0pt,justify:false);c}
  let mid(c)=align(center,no(c))
  let tx(n,f,c,b:false)=text(size:n,font:f,weight:if b{"bold"}else{"regular"},c)
  let blk(n,c)=tx(n,zh-sans,c,b:true)
  let br()=pagebreak(weak:true)
  let title=[#g("title")#if g("subtitle")!=""{linebreak();g("subtitle")}]
  let nt=counter("cynu-note")
  let refs=<cynu-note-data>
  let hb=counter(heading)
  let znum(n)=str(n).clusters().map(c=>"０１２３４５６７８９".clusters().at(int(c))).join()
  let hnum(..n)={
    let a=n.pos()
    if a.len()==1{numbering("一、",a.last())}
    else if a.len()==2{numbering("（一）",a.last())}
    else if a.len()==3{znum(a.last())+"、"}
    else if a.len()==4{"（"+znum(a.last())+"）"}
    else{("①","②","③","④","⑤","⑥","⑦","⑧","⑨","⑩").at(a.last() - 1,default:"（"+znum(a.last())+"）")}
  }
  let fnum(n)={numbering("(1.1)",calc.max(1,hb.get().at(0,default:1)),n)}
  set document(title:g("title"),author:if author==""{()}else{(author,)})
  set footnote.entry(separator:none,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  set page(paper:"a4",margin:(x:31.7mm,y:25.4mm),header:none,footer:none)
  set text(size:12pt,font:song,lang:"zh",top-edge:.91em,bottom-edge:-.09em)
  set par(first-line-indent:(amount:24pt,all:true),leading:10pt,spacing:10pt,justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #set par(first-line-indent:0pt,justify:false,leading:11pt,spacing:11pt)
      #v(62pt)
      #mid(blk(24pt,[朝阳师范高等专科学校]))
      #v(24pt)
      #mid(tx(18pt,song,[毕业论文]))
      #v(51pt)
      #mid(tx(18pt,song,title))
      #v(53pt)
      #align(center,block(width:85%,tx(18pt,song,grid(columns:(auto,1fr),column-gutter:12pt,row-gutter:18pt,
        ..(("系　　别",g("department")),("专　　业",g("major")),("年　　级",g("grade")),
        ("姓　　名",author),("指导教师",g("supervisor"))).map(((k,x))=>
          ([#k：],block(width:100%,inset:(bottom:2pt),stroke:(bottom:.6pt),align(center,[#x])))
        ).flatten()))))
    ]
  }
  context if query(heading.where(outlined:true)).len()>0 {
    mid(tx(26pt,song,[目录]))
    v(22pt)
    show outline.entry:it=>context{
      let l=it.element.location()
      let n=counter(page).at(l).first()
      no(tx(12pt,song,[#link(l,it.indented(it.prefix(),it.element.body+h(.4em)+box(width:1fr,repeat[·])+h(.4em)+str(n)))]))
    }
    outline(title:none,indent:1em)
    br()
  }
  set page(header:mid(blk(10.5pt,[#g("title")])),
    footer:context{mid(tx(10.5pt,song,str(counter(page).get().first())))})
  counter(page).update(1)
  mid(blk(16pt,title))
  v(12pt)
  if has("abstract"){
    no([#blk(12pt,[摘　要：])#tx(12pt,zh-kai,s("abstract"))])
  }
  if g("keywords")!=""{
    no([#blk(12pt,[关键词：])#tx(12pt,zh-kai,[#g("keywords").replace(regex("[,，;；] *"),"；")])])
  }
  let tag(c)=heading(numbering:none,outlined:false,c)
  set heading(numbering:hnum,supplement:none)
  show heading:it=>context{
    if it.level==1 and it.numbering!=none{counter(math.equation).update(0)}
    let amount=if it.numbering==none{[]}else{numbering(it.numbering,..hb.at(it.location()))+h(.35em)}
    let font=if it.level==1{zh-sans}else if it.level==2{zh-kai}else{song}
    block(width:100%,sticky:true,above:10pt,below:10pt,no(tx(12pt,font,amount+it.body,b:it.level==1)))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption.where(kind:image):set text(font:zh-kai)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:fnum,number-align:right)
  show footnote:it=>{
    nt.step()
    context{
      let n=nt.get().first()
      [#metadata((n:n,c:it.body))#refs]
      super(link(label("cynu-note-"+str(n)),[#n]))
    }
  }
  s("body")
  context{
    let notes=query(refs)
    if notes.len()>0{
      tag([注释])
      for x in notes{
        let n=x.value.n
        let k=label("cynu-note-"+str(n))
        block(width:100%)[#metadata(n)#k#no([#link(x.location(),[\[#n\]])#h(.4em)#{show footnote: it=>it.body;x.value.c}])]
      }
    }
  }
  if has("bibliography"){
    tag([参考文献])
    no(render-bib(s("bibliography"),size:12pt,leading:10pt,entry-spacing:10pt))
  }
  if has("abstract-en"){
    no([#tx(12pt,latin-sans,[Abstract:],b:true) #tx(12pt,latin-serif,s("abstract-en"))])
    if g("keywords_en")!=""{
      no([#tx(12pt,latin-sans,[Keywords:],b:true) #tx(12pt,latin-serif,[#g("keywords_en")])])
    }
  }
  if has("appendix"){
    heading(numbering:none,[附录])
    {set heading(outlined:false,numbering:none);s("appendix")}
  }
}
