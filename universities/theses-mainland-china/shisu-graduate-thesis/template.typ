#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let b=meta.is_blind
  let p(k)=if b{""}else{g(k)}
  let a=if b{()}else{meta.authors.map(x=>x.name)}
  let school="上海外国语大学"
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
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  show link:set text(fill:black)
  insert("cover_pdf")
  leaf({
    v(28mm);c(school,size:18pt);v(8pt);c(degree+"学位论文",size:18pt)
    v(.9fr);c(meta.title,size:22pt)
    if g("subtitle")!=""{v(8pt);c([——#g("subtitle")],size:18pt)}
    v(1.25fr)
    line-of("院系",p("college"));line-of("学科专业",g("major"));line-of("姓名",a.join("、"));line-of("指导教师",p("advisor"))
    v(.65fr);c(g("date"));v(12mm)
  })
  leaf({
    set text(lang:"en")
    let title=if g("title_en")==""{meta.title}else{g("title_en")}
    let college=p("college_en")
    let qual=if g("degree_en")!=""{g("degree_en")}else if degree=="博士"{"Doctor of Philosophy"}else{"Master of Arts"}
    v(20mm)
    c(if g("school_foreign")==""{"Shanghai International Studies University"}else{g("school_foreign")},size:14pt)
    v(1fr);c(upper(title),size:14pt);v(1fr)
    if g("school_foreign")==""{
      if college!=""{c([A Thesis Submitted to the #college],size:14pt);v(10pt)}
      c([In Partial Fulfillment of the Requirements for],size:14pt);v(10pt);c([The Degree of #qual],size:14pt)
    }else{c(college,size:14pt);v(10pt);c(qual,size:14pt)}
    v(1fr)
    if not b{
      let author=if p("author_en")==""{a.join("、")}else{p("author_en")}
      if author not in (none, ""){if g("school_foreign")==""{c([By],size:14pt);v(10pt)};c(author,size:14pt);v(10pt)}
      if p("advisor_en")!=""{c(if g("school_foreign")==""{[Under the Supervision of #p("advisor_en")]}else{p("advisor_en")},size:14pt)}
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
    insert("defense_pdf")
  }
  set heading(numbering:"1.1")
  show heading:it=>{
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    let n=it.level
    align(if n==1{center}else{left},block(above:12pt,below:8pt,sticky:true,
      text(it,size:(16pt,14pt,12pt).at(n - 1,default:12pt),weight:"bold")))
  }
  let sec(t,body,listed:true)={new();heading(t,numbering:none,outlined:listed);body}
  let kw(label,x,sep)=if x.len()>0{
    v(12pt);block({set par(first-line-indent:0pt);[#strong(label)#x.join(sep)]})
  }
  let folio(n)=context c(counter(page).display(n),size:10.5pt,w:"regular")
  let style-at(loc)={
    let m=query(<shisu-main>).at(0,default:none)
    if m!=none and loc.page()>=m.location().page(){"1"}else{"I"}
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(style-at(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  set page(..sheet,numbering:none,header:none,footer:folio("I"),footer-descent:8mm)
  counter(page).update(1)
  if not b and s("acknowledgements")!=[]{sec([致谢],s("acknowledgements"))}
  if s("abstract")!=[]{sec([摘要],{s("abstract");kw([关键词：],meta.keywords_list,"；")})}
  if s("abstract-en")!=[]{
    let label=if g("abstract_label")==""{[Abstract]}else{[ #g("abstract_label")]}
    let keys=if g("keywords_label")==""{[Keywords: ]}else{[#g("keywords_label") ]}
    sec(label,{set text(lang:"en");s("abstract-en");kw(keys,meta.keywords_en_list,"; ")})
  }
  new();set page(..sheet,numbering:none,header:none,footer:none)
  let xs=nodes(slots.body)
  if xs.any(root){
    sec([目录],outline(title:none,depth:6,indent:1em),listed:false)
    if g("catalogs")==true{
      sec([插图目录],outline(title:none,target:figure.where(kind:image)),listed:false)
      sec([表格目录],outline(title:none,target:figure.where(kind:table)),listed:false)
    }
  }
  new();set page(..sheet,numbering:none,header:none,footer:folio("1"),footer-descent:8mm)
  counter(page).update(1)
  [#metadata(none)<shisu-main>]
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(numbering:"(1)",number-align:right)
  let series(parts)=for x in parts{if root(x){new()};x}
  series(xs)
  if slots.bibliography!=none and slots.bibliography!=[]{
    sec(if g("bibliography_label")==""{[参考文献]}else{[#g("bibliography_label")]},
      {
        let es=slots.bib_entries
        let langs=es.map(e=>e.lang.split("-").first()).dedup()
        render-bib(slots.at("bib_manual", default: none),size:12pt,entry-spacing:0pt,leading:8pt)
        {for lg in langs{render-bib(oni-bib-default(entries:es.filter(e=>e.lang.split("-").first()==lg)),size:12pt,entry-spacing:0pt,leading:8pt)}}
      })
  }
  let paras(txt)=for x in txt.split("\n"){if x!=""{par(x)}}
  if g("additional_notes")!=""{sec([注释],paras(g("additional_notes")))}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if s("appendix")not in (none,[],[ ]){pagebreak(weak:true);render-appendix(s("appendix"))}
  if not b and s("biography")!=[]{sec([作者简介],s("biography"))}
  if p("afterword_text")!=""{sec([后记],paras(p("afterword_text")))}
  insert("quality_pdf")
}
