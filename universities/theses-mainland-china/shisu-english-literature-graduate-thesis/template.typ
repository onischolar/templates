#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let b=meta.is_blind
  let p(k)=if b{""}else{g(k)}
  let a=if b{()}else{meta.authors.map(x=>x.name)}
  let school="上海外国语大学"
  let cn-body=g("doctoral")==true and g("chinese_body")==true
  let degree=if g("doctoral")==true{"博士"}else{"硕士"}
  let face=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(x:31.7mm,y:25.4mm))
  let c(body,size:15pt,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    text([#body],size:size,weight:w)
  })
  let leaf(body)=page(..sheet,numbering:none,header:none,footer:none,{set par(spacing:0pt);body})
  let new()=pagebreak(weak:true)
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.depth==1
  let insert(k)=if not b and p(k)!=""{
    let strnum=g(k+"_count")
    let count=if strnum.match(regex("^[1-9][0-9]?$"))==none{1}else{int(strnum)}
    oni-embed-pdf-pages(p(k),pages:range(1,count+1))
  }
  let line-of(label,value)=if value!=""{c([#label：#value]);v(8pt)}
  show:oni-academic-defaults
  set document(title:meta.title,author:a)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  show link:set text(fill:black)
  insert("cover_pdf")
  leaf({
    v(28mm);c(school,size:18pt);v(8pt);c(degree+"学位论文",size:18pt)
    v(.9fr);c(meta.title,size:22pt)
    if g("subtitle")!=""{v(8pt);c([——#g("subtitle")],size:18pt)}
    v(1.25fr)
    line-of("院系",if b{""}else{"英语学院"});line-of("学科专业","英语语言文学");line-of("姓名",a.join("、"));line-of("指导教师",p("advisor"))
    v(.65fr);c(g("date"));v(12mm)
  })
  leaf({
    set text(lang:"en")
    let title=if g("title_en")==""{meta.title}else{g("title_en")}
    let college=if b{""}else{"School of English Studies"}
    let qual=if g("degree_en")!=""{g("degree_en")}else if degree=="博士"{"Doctor of Philosophy"}else{"Master of Arts"}
    v(20mm)
    c([Shanghai International Studies University],size:14pt)
    v(1fr);c(upper(title),size:14pt);v(1fr)
    if college!=""{c([A Thesis Submitted to the #college],size:14pt);v(10pt)}
    c([In Partial Fulfillment of the Requirements for],size:14pt);v(10pt);c([The Degree of #qual],size:14pt)
    v(1fr)
    if not b{
      let author=if p("author_en")==""{a.join("、")}else{p("author_en")}
      if author not in (none, ""){c([By],size:14pt);v(10pt);c(author,size:14pt);v(10pt)}
      if p("advisor_en")!=""{c([Under the Supervision of #p("advisor_en")],size:14pt)}
    }
    v(1fr);c(g("date_en"),size:14pt);v(16mm)
  })
  if not b{
    if p("declaration_pdf")!=""{insert("declaration_pdf")}
    else{leaf({
      v(17mm);c([学位论文原创性声明],size:18pt);v(16pt)
      [本人郑重声明：本学位论文是在导师的指导下，本人独立进行研究取得的成果。除文中已经加以标注和致谢的部分外，本论文不包含任何其他个人或集体已经发表或撰写过的作品和成果，也不包含本人为获得任何教育机构的学位或学历而使用过的材料。对本文研究做出贡献的个人或集体，均已在文中以明确方式说明。本人对所写的内容负责，并完全意识到本声明法律结果由本人承担。]
      v(13pt);[学位论文作者签名：];v(8pt);[签名日期：　　　年　　月　　日]
      v(22mm);c([学位论文使用授权声明],size:18pt);v(16pt)
      [本人完全了解学校有关保留、使用学位论文的规定，同意上海外国语大学保留并向有关部门或机构送交论文的书面版和电子版，允许论文被查阅和借阅。本人授权上海外国语大学将本论文的全部或部分内容网上公开或编入有关数据库进行检索，可以采用影印、缩印或扫描等方式保存和汇编本论文。对于保密论文，按保密的有关规定和程序处理。]
      v(12pt);[学位论文作者签名：　　　　　　签名日期：　　年　　月　　日];v(7pt)
      [导师签名：　　　　　　　　　　签名日期：　　年　　月　　日]
    })}
    insert("committee_pdf")
    insert("defense_pdf")
  }
  let chapters(..xs)={
    let n=xs.pos()
    let words=("One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten",
      "Eleven","Twelve","Thirteen","Fourteen","Fifteen","Sixteen","Seventeen","Eighteen","Nineteen","Twenty")
    if n.len()>1{numbering("1.1",..n)}
    else if cn-body{[第#numbering("一",n.first())章]}
    else{[Chapter #words.at(n.first() - 1,default:str(n.first()))]}
  }
  set heading(numbering:chapters)
  show heading:it=>{
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    let n=it.level
    align(if n==1{center}else{left},block(above:12pt,below:8pt,sticky:true,
      text(it,size:(16pt,15pt,14pt,12pt).at(n - 1,default:12pt),weight:"bold")))
  }
  let sec(t,body,listed:true)={new();heading(t,numbering:none,outlined:listed);body}
  let kw(label,x,sep)=if x.len()>0{
    v(12pt);block({set par(first-line-indent:0pt);[#strong(label)#x.join(sep)]})
  }
  let folio(n)=context c(counter(page).display(n),size:10.5pt,w:"regular")
  let style-at(loc)={
    let m=query(<shisu-main>).at(0,default:none)
    if m!=none and loc.page()>=m.location().page(){"1"}else{"i"}
  }
  show outline.entry:it=>{
    let mark=it.element.body
    let entry=if mark==[摘要]{[Abstract (Chinese)]}else if mark==[Abstract]{[Abstract (English)]}else{it.body()}
    link(it.element.location(),it.indented(it.prefix(),[
    #entry#h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(style-at(it.element.location()),..counter(page).at(it.element.location()))
  ]))}
  set page(..sheet,numbering:none,header:none,footer:folio("i"),footer-descent:8mm)
  counter(page).update(1)
  if not b and s("acknowledgements")!=[]{sec([Acknowledgements],s("acknowledgements"))}
  if s("abstract")!=[]{sec([摘要],{s("abstract");kw([关键词：],meta.keywords_list,"；")})}
  if s("abstract-en")!=[]{
    let label=[Abstract]
    let keys=[Keywords: ]
    sec(label,{set text(lang:"en");s("abstract-en");kw(keys,meta.keywords_en_list,"; ")})
  }
  new();set page(..sheet,numbering:none,header:none,footer:none)
  let xs=nodes(slots.body)
  if xs.any(root){
    sec(text([Contents],size:16pt,weight:"bold"),outline(title:none,depth:3,indent:1em),listed:false)
    if g("catalogs")==true{
      sec([List of Figures],outline(title:none,target:figure.where(kind:image)),listed:false)
      sec([List of Tables],outline(title:none,target:figure.where(kind:table)),listed:false)
    }
  }
  new();set page(..sheet,numbering:none,header:none,footer:folio("1"),footer-descent:8mm)
  counter(page).update(1)
  [#metadata(none)<shisu-main>]
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:if cn-body{[图]}else{[Figure]})
  show figure.where(kind:table):set figure(supplement:if cn-body{[表]}else{[Table]})
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(numbering:"(1)",number-align:right)
  let series(parts)={
    let special=false
    for x in parts{
      if root(x){
        new()
        let t=x.body.at("text",default:"")
        special=t!="" and t.match(regex("(?i)^(introduction|conclusion|绪论|结论)$"))!=none
      }
      if special and x.func()==heading{
        let h=heading(x.body,depth:x.depth,numbering:if root(x){none}else{(..ns)=>numbering("1.1",..ns.pos().slice(1))})
        let l=x.at("label",default:none)
        if l==none{h}else{[#h#l]}
      }else{x}
    }
  }
  {
    set text(lang:if cn-body{"zh"}else{"en"})
    set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt)
    show regex("\p{script=Han}+"):set text(size:10.5pt) if not cn-body
    show heading:it=>{
      let n=it.level
      set par(first-line-indent:0pt,leading:6pt,justify:false)
      show regex("\p{script=Han}+"):set text(size:(16pt,15pt,14pt,12pt).at(n - 1,default:12pt))
      align(if n==1{center}else{left},block(above:12pt,below:8pt,sticky:true,
        text(it,size:(16pt,15pt,14pt,12pt).at(n - 1,default:12pt),weight:"bold")))
    }
    show quote.where(block:false):set text(size:10.5pt)
    show quote.where(block:true):it=>block(inset:(x:2em),above:9pt,below:9pt,{
      set par(first-line-indent:0pt,leading:1.5pt,spacing:0pt)
      set text(size:10.5pt);it.body
    })
    series(xs)
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    let cs=g("style")
    let bib=if cs=="modern-language-association" or cs.starts-with("modern-language-association-"){[Works Cited]}else{[References]}
    sec(if g("bibliography_label")==""{if cn-body{[参考文献]}else{bib}}else{[#g("bibliography_label")]},
      render-bib(slots.bibliography,size:12pt,entry-spacing:8.7pt,leading:8.7pt))
  }
  let paras(txt)=for x in txt.split("\n"){if x!=""{par(x)}}
  if g("additional_notes")!=""{sec(if cn-body{[注释]}else{[Notes]},paras(g("additional_notes")))}
  if s("appendix")!=[]{sec(if cn-body{[附录]}else{[Appendix]},{set heading(numbering:none);s("appendix")})}
  if not b and s("biography")!=[]{sec(if cn-body{[作者简介]}else{[Author Biography]},s("biography"))}
  if p("afterword_text")!=""{sec(if cn-body{[后记]}else{[Afterword]},paras(p("afterword_text")))}
  insert("quality_pdf")
}
