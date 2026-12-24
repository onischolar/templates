#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let ug=true
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let a=if blind{()}else{meta.authors.map(x=>x.name)}
  let authors=a.join("、")
  let affiliations=if blind{""}else if p("author_affiliation")!=""{p("author_affiliation")}
    else{meta.authors.map(x=>x.affiliation_list.map(y=>y.name)).flatten().filter(x=>x!="").dedup().join("；")}
  let affiliations-en=if blind{""}else if p("author_affiliation_en")!=""{p("author_affiliation_en")}
    else{meta.authors.map(x=>x.affiliation_list.map(y=>y.at("name_en",default:""))).flatten().filter(x=>x!="").dedup().join("; ")}
  let author-en=if blind{""}else if p("author_en")!=""{p("author_en")}
    else{meta.authors.map(x=>x.at("name_en",default:"")).filter(x=>x!="").join(", ")}
  let face=zh-serif
  let en=latin-serif
  let hei=zh-sans
  let is-double=not ug and g("duplex")==true
  let a4=(paper:"a4",margin:if is-double{(inside:35mm,outside:25mm,top:30mm,bottom:25mm)}else{(left:35mm,right:25mm,top:30mm,bottom:25mm)})
  let covers=(paper:"a4",margin:(x:34mm,y:32mm))
  let fmt(c,n:16pt,f:face,w:"bold")=text(c,font:f,size:n,weight:w)
  let centered(c,n:16pt,f:face,w:"bold")=align(center,block({
    set par(first-line-indent:0pt,leading:6pt,justify:false);fmt(c,n:n,f:f,w:w)
  }))
  let new()=pagebreak(weak:true)
  let leaf(c)=page(..covers,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let asset(k)=if p(k)!=""{oni-embed-pdf-pages(p(k),pages:(1,))}
  let rule(w)=box(width:w,line(length:100%,stroke:.45pt))
  let fill(c)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),align(center, {
    set par(leading:4pt,first-line-indent:0pt,justify:false);box(height:12pt);c
  }))
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let ch1(c)=c.func()==heading and c.depth==1
  let xs=nodes(slots.body)
  let render-num(..n)={let z=n.pos();if z.len()==1{numbering("1.",..z)}else{numbering("1.1",..z)}}
  let full-title=[#meta.title#if g("subtitle")!=""{linebreak();g("subtitle")}]
  let school=if blind{"XX大学"}else{"西南大学"}
  let school-en=if blind{"XX University"}else{"Southwest University"}
  let line-mode=(left+horizon,center+horizon)

  let cover-label=[本科毕业论文（设计）]
  let contribution=[
    本人郑重声明：所呈交的毕业论文（设计），是本人在指导老师的指导下，独立进行研究工作所取得的成果，成果不存在知识产权争议。尽我所知，除文中已经注明引用的内容外，本论文（设计）不含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体均已在文中以明确方式标明。
    声明的法律后果由本人承担。
  ]
  let grant=[
    本人完全了解西南大学关于收集、保存、使用毕业论文（设计）的规定。
    本人愿意按照学校要求提交论文（设计）的印刷本和电子版，同意学校保存论文（设计）的印刷本和电子版，或采用影印、数字化或其它复制手段保存论文（设计）；同意学校在不以营利为目的的前提下，建立目录检索与阅览服务系统，公布论文（设计）的部分或全部内容，允许他人依法合理使用。
    （保密论文在解密后遵守此规定）
  ]

  show:oni-academic-defaults
  set document(title:meta.title,author:a)
  set text(font:face, size:if ug or g("small_body")!=true{12pt}else{10.5pt},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:if ug{6pt}else if g("small_body")==true{7.5pt}else{8pt},spacing:if ug{6pt}else if g("small_body")==true{7.5pt}else{8pt},justify:true)
  set heading(numbering:render-num)
  show heading:h=>{
    let d=h.level
    let n=if ug{(14pt,12pt,12pt).at(d - 1,default:12pt)}else{(16pt,14pt,12pt).at(d - 1,default:12pt)}
    let type=if ug and d>=3{face}else{hei}
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    align(if d==1{center}else{left},block(sticky:true,above:n/2,below:n/2,fmt(h,n:n,f:type)))
  }
  let mark-slot(c)=heading(c,numbering:none,supplement:[SWU abstract outline])
  show heading.where(supplement:[SWU abstract outline]):h=>box(width:0pt,height:0pt)
  let footer(k)=context{
    let end=query(<swu-front-end>).at(0,default:none)
    if not is-double or k!="I" or end==none or here().page()<=end.location().page(){
      align(if not is-double{center}else if calc.odd(here().page()){right}else{left},
      fmt(counter(page).display(k),n:9pt,f:en,w:"regular"))
    }
  }
  let actual-head(c)=block(width:100%,{
    set text(font:face,size:10.5pt)
    set par(first-line-indent:0pt,leading:3pt,justify:false)
    c
    v(1pt);line(length:100%,stroke:1.6pt);v(1pt);line(length:100%,stroke:.65pt)
  })
  let label-wide=[#school#cover-label]
  let main-head=if blind or ug{none}else{context{
    let pos=here()
    let anchor=query(<swu-main>).at(0,default:none)
    let chapters=query(heading.where(level:1)).filter(h=>anchor!=none and h.location().page()>=anchor.location().page() and h.location().page()<=pos.page())
    let c=chapters.at(-1,default:none)
    let right-head=if c==none{[]}else if c.numbering!=none{[#numbering(c.numbering,..counter(heading).at(c.location())) #c.body]}else{c.body}
    actual-head(if is-double{align(center,if calc.odd(pos.page()){right-head}else{label-wide})}
      else{grid(columns:(1fr,1fr),align:(left,right),label-wide,right-head)})
  }}
  let abs-head(title)=if blind or ug{none}else{context{
    actual-head(if is-double{align(center,if calc.odd(here().page()){title}else{label-wide})}
      else{grid(columns:(1fr,1fr),align:(left,right),label-wide,title)})
  }}
  let cover-rows=if ug{(("学　　院：",p("college")),("专　　业：",g("major")),
    ("姓　　名：",authors),("学　　号：",p("student_id")),("指导教师：",p("advisor")),("答辩日期：",p("defense_date")))}
    else{(("论文作者：",authors),("指导教师：",p("advisor")),("学科专业：",g("major")),
      ("研究方向：",g("research_area")),("提交日期：",p("submit_date")),("答辩日期：",p("defense_date")),("授予单位：",school))}
  let cover-body()={
    grid(columns:(1fr,1fr),align:(left,right),
      if blind {box(width:32mm,height:32mm)}else{image("badge.png",width:32mm)},
      if blind{if not ug and g("review_code")!=""{[学　号：#g("review_code")]}}else{
        set text(size:10.5pt);[单位代码：10635#if not ug{linebreak();[学　号：#g("student_id")]}]
      })
    v(5mm)
    if blind{centered(school,n:26pt,f:hei)}else{align(center,image("wordmark.png",width:59mm))}
    v(5mm);centered(cover-label,n:28pt,f:hei,w:"regular")
    v(8mm);centered(full-title,n:22pt,w:"regular")
    v(11mm)
    set text(size:14pt)
    align(center,block(width:113mm,grid(columns:(29mm,1fr),row-gutter:4.5pt,align:line-mode,
      ..cover-rows.map(((k,v))=>(k,fill(v))).flatten())))
    v(9mm)
    if not ug{centered([中国·重庆],n:13pt,w:"regular");v(4mm)}
    centered(p("date"),n:13pt,w:"regular")
  }
  if p("cover_pdf")!=""{asset("cover_pdf")}else{leaf(cover-body())}
  if not ug{
    if p("title_pdf")!=""{asset("title_pdf")}else{leaf(cover-body())}
    leaf({
      set text(font:en,lang:"en",size:14pt)
      v(20mm)
      if g("title_en")!=""{centered(g("title_en"),n:23pt,f:en);v(14mm)}
      if not blind{centered([By #p("author_en")],n:16pt,f:en,w:"regular");v(12mm)}
      centered([A dissertation submitted to the Graduate School of #school-en],n:16pt,f:en,w:"regular")
      v(10mm)
      if g("degree_en")!=""{centered([In partial fulfillment of the requirements for the degree of #g("degree_en")],n:16pt,f:en,w:"regular");v(9mm)}
      if p("college_en")!=""{centered(p("college_en"),n:14pt,f:en,w:"regular");v(8mm)}
      if p("advisor_en")!=""{centered([Written under the direction of #p("advisor_en")],n:14pt,f:en,w:"regular");v(8mm)}
      centered([Chongqing, P.R. China],n:14pt,f:en,w:"regular")
      centered(p("date_en"),n:14pt,f:en,w:"regular")
    })
  }
  let marks()={
    let sig(label)=[#label 签名：#rule(65pt)]
    let date=[签名日期：#rule(26pt)年#rule(15pt)月#rule(15pt)日]
    if ug{align(right,sig([作者]));v(6pt);align(right,date)}
    else{grid(columns:(1fr,1fr),column-gutter:22pt,row-gutter:14pt,sig([作者]),sig([导师]),date,date)}
  }
  if p("statement_pdf")!=""{asset("statement_pdf")}
  else if not blind or not ug{leaf({
    set text(size:12pt);set par(leading:7pt)
    centered(if ug{[独 创 声 明]}else{[独创性声明]},n:18pt);v(14pt)
    if not ug{[学位论文题目：#meta.title];v(8pt)}
    contribution
    v(14pt);marks();v(23pt)
    centered(if ug{[毕业论文（设计）使用授权声明]}else{[学位论文版权使用授权书]},n:18pt);v(14pt)
    grant
    if not ug{v(7pt);[本论文公开时间：□获学位当年；□推迟1年；□推迟2年。]}
    v(15pt);marks()
  })}
  let is-main(pos)={let m=query(<swu-main>).at(0,default:none);m!=none and pos.page()>=m.location().page()}
  set page(..a4,header:none,footer:footer("I"),footer-descent:5mm,numbering:none)
  counter(page).update(1)
  if xs.any(ch1){
    centered([目　录],n:18pt,f:hei);v(14pt)
    show outline.entry:it=>{
      let pos=it.element.location()
      link(pos,it.indented(it.prefix(),[
        #set text(font:face,size:12pt)
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context fmt(numbering(if is-main(pos){"1"}else{"I"},..counter(page).at(pos)),n:12pt,f:en,w:"regular")
      ]))
    }
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    outline(title:none,depth:2,indent:1em)
    new()
  }
  if "abstract" in slots{
    set page(..a4,header:abs-head([摘　要]),header-ascent:7mm,footer:footer("I"),footer-descent:5mm,numbering:none)
    mark-slot([摘要])
    if ug{
      centered(full-title,n:18pt,f:hei);v(8pt)
      if not blind and authors!=""{centered(authors,n:12pt,w:"regular")}
      if affiliations!=""{centered(affiliations,n:12pt,w:"regular")}
      v(11pt);par([#strong([摘　要：])#slots.abstract])
    }else{centered([摘　要],n:18pt,f:hei);v(12pt);slots.abstract}
    if meta.keywords_list.len()>0{v(7pt);par([#strong([关键词：])#meta.keywords_list.join("；")])}
    if not ug{if not ("abstract-en" in slots){[#metadata(none)<swu-front-end>]};new()}
  }
  if "abstract-en" in slots{
    set page(..a4,header:abs-head([ABSTRACT]),header-ascent:7mm,footer:footer("I"),footer-descent:5mm,numbering:none)
    mark-slot([ABSTRACT])
    v(10pt)
    {set text(font:en,lang:"en")
    if ug{
      if g("title_en")!=""{centered(g("title_en"),n:18pt,f:en)}
      if author-en!=""{centered(author-en,n:12pt,f:en,w:"regular")}
      if affiliations-en!=""{centered(affiliations-en,n:12pt,f:en,w:"regular")}
      v(8pt);par([*Abstract: *#slots.at("abstract-en")])
    }else{centered([ABSTRACT],n:18pt,f:en);v(12pt);slots.at("abstract-en")}
    if meta.keywords_en_list.len()>0{v(7pt);par([*Keywords:* #meta.keywords_en_list.join("; ")])}}
    [#metadata(none)<swu-front-end>];new()
  }
  if not ug and is-double{pagebreak(weak:true,to:"odd")}else{new()}
  set page(..a4,header:main-head,header-ascent:7mm,footer:footer("1"),footer-descent:5mm,numbering:none)
  counter(page).update(1);[#metadata(none)<swu-main>]
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,font:if ug{face}else{hei})
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):it=>align(center,block(width:86%,it))
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let c=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.caption!=none and f.numbering!=none{
          centered([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:10.5pt,w:"regular");v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,table.header(c,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    };f
  }
  set math.equation(supplement:[式],number-align:right)

  let ch=counter(heading)
  let fig-n=if ug{n=>str(ch.get().at(0,default:1))+"-"+str(n)}else{"1"}
  show figure.where(kind:image):set figure(numbering:fig-n)
  show figure.where(kind:table):set figure(numbering:fig-n)
  set math.equation(numbering:if ug{n=>[（#str(ch.get().at(0,default:1))-#str(n)）]}else{"(1)"})
  for item in xs{
    if ch1(item){
      if is-double and item.body==[文献综述]{pagebreak(weak:true,to:"odd")}else{new()}
      if ug{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    }
    item
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();heading([参考文献],numbering:none)
    render-bib(slots.bibliography,size:if ug{12pt}else{10.5pt},leading:6pt,entry-spacing:0pt)
  }
  let ack()=if not blind and "acknowledgements" in slots{
    new();heading([致谢],numbering:none);slots.acknowledgements
  }
  if ug{ack()}
  if "appendix" in slots{
    let extra=nodes(slots.appendix)
    if extra.any(ch1){
      let k=extra.position(ch1)
      let prefix=extra.slice(0,k)

      let ix=0
      for e in (extra.at(k),)+prefix+extra.slice(k+1){
        if ch1(e){
          new();ix+=1
          counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
          if ug{counter(math.equation).update(0)}
          let h=heading([附录 #numbering("A",ix)#h(.5em)#e.body],numbering:none)
          let tag=e.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((ix,0))
        }else{
          let i=calc.max(1,ix);set heading(numbering:(..n)=>numbering("A.1",..n.pos()))
          let nr=n=>numbering("A",i)+"-"+str(n)
          show figure.where(kind:image):set figure(numbering:nr)
          show figure.where(kind:table):set figure(numbering:nr)
          set math.equation(numbering:if ug{n=>[（#nr(n)）]}else{"(1)"})
          e
        }
      }
    }else{
      new();heading([附录],numbering:none)
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(numbering:n=>numbering("A-1",1,n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A-1",1,n))
      if ug{counter(math.equation).update(0)}
      set math.equation(numbering:if ug{n=>[（#numbering("A-1",1,n)）]}else{"(1)"})
      slots.appendix
    }
  }
  if not ug{ack()}
  if not blind and not ug and "publications" in slots{new();heading([在学期间所发表的文章],numbering:none);slots.publications}
  if not blind and not ug and g("doctoral")==true and g("spine")==true{
    new()
    let title=meta.title.clusters()
    let split=title.len()>32
    let width=if split or str(g("spine_width"))=="15"{15mm}else{10mm}
    let vertical(chars)=stack(dir:ttb,spacing:0pt,..chars.map(c=>box(height:14pt,fmt(c,n:14pt,f:hei,w:"regular"))))
    page(width:width,height:297mm,margin:(top:50mm,bottom:50mm,x:1mm),
      header:none,footer:none,numbering:none,{
        align(center,if split{
          let cut=calc.ceil(title.len()/2)
          grid(columns:(14pt,14pt),column-gutter:3pt,vertical(title.slice(cut)),vertical(title.slice(0,cut)))
        }else{vertical(title)})
        v(1fr)
        align(center,vertical(school.clusters()))
      })
  }
}
