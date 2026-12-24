#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:30mm,bottom:24mm,x:25mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let chapter(..xs)=numbering("1.1.1.1",..xs.pos())
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#c],size:n,font:f,weight:w)
  })
  let leaf(c,m:margin)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let ug=true
  let doctoral=not ug and g("doctoral")==true
  let prof=not ug and not doctoral and g("professional")==true
  let school="南京理工大学"
  let kind=if ug{"毕业设计（论文）报告"}else if doctoral{"博士学位论文"}else if prof{"硕士专业学位论文"}else{"硕士学位论文"}
  let kind-en=if doctoral{"Ph.D.Dissertation"}else if prof{"Professional Master’s Thesis"}else{"Master’s Thesis"}
  let full-title=meta.title
  let blanks()=leaf(box(width:0pt,height:0pt))
  let form(rows)={
    set par(first-line-indent:0pt,leading:7pt,spacing:0pt,justify:false)
    grid(columns:(42mm,1fr),column-gutter:3pt,row-gutter:12pt,align:left+horizon,
      ..rows.map(((k,b))=>(text(k,size:14pt,weight:"bold"),block(width:100%,inset:(bottom:3pt),stroke:(bottom:.4pt),text([#b],size:14pt)))).flatten())
  }
  leaf({
    if not ug{
      set par(first-line-indent:0pt,leading:5pt,justify:false)
      grid(columns:(1fr,1fr),[分类号：#g("class_code")],[密级：#g("confidentiality")#(if g("period")!=""{[★ #g("period")]})],
        [UDC：#g("udc")],[])
    }
    v(8mm);align(center,image("wordmark.jpg",width:125.3mm))
    v(20pt);cen(kind,n:24pt,w:"bold")
    v(1fr);cen(full-title,n:22pt,w:"bold")
    v(.8fr);cen(names.join("、"),n:16pt)
    if ug and p("student_id")!=""{v(10pt);cen(p("student_id"),n:14pt)}
    v(1fr)
    form(if ug{
      (("指导教师",p("advisor")),..(if p("coadvisor")!=""{(("",[#p("coadvisor")（校外）]),)}else{()}),
        ("学生学院",p("department")),("专业",g("major")),("研究方向",g("research")),("提交时间",g("date")))
    }else{
      (("指导教师姓名",p("advisor")),("学位类别",g("degree_class")),(if prof{"专业名称"}else{"学科名称"},g("major")),
        ("研究方向",g("research")),("论文提交时间",g("date")))
    })
    v(.2fr)
  });blanks()
  leaf({
    v(1fr)
    if not ug{cen(kind,n:22pt,w:"bold");v(26pt)}
    cen(full-title,n:22pt,w:"bold");v(1.4fr)
    if not anonymous{
      cen([作 者：#names.join("、")],n:16pt);v(9pt)
      cen([指导教师：#p("advisor")],n:16pt)
      if ug and p("coadvisor")!=""{v(5pt);cen([#p("coadvisor")（校外）],n:16pt)}
    }
    v(2fr);cen(school,n:18pt,w:"bold");v(10pt);cen(g("date"),n:14pt);v(1fr)
  });blanks()
  leaf({
    v(1fr)
    if not ug{cen(kind-en,n:22pt,f:latin-serif,w:"bold");v(16pt)}
    cen(g("title_en"),n:22pt,f:latin-serif,w:"bold");v(1.5fr)
    if not anonymous{
      cen([By],n:16pt,f:latin-serif);v(9pt);cen(p("author_en"),n:16pt,f:latin-serif);v(10pt)
      cen([Supervised by #p("advisor_en")#(if ug and p("coadvisor_en")!=""{[ & #p("coadvisor_en")]})],n:16pt,f:latin-serif)
    }
    v(1.6fr);cen([Nanjing University of Science & Technology],n:16pt,f:latin-serif,w:"bold")
    v(10pt);cen(g("date_en"),n:14pt,f:latin-serif);v(1fr)
  });blanks()
  if not anonymous and g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
  else{
    leaf({
      let sign=if ug{"学生签名："}else{"研究生签名："}
      let t=if ug{"本毕业设计（论文）"}else{"本学位论文"}
      cen(if ug{[原创性声明]}else{[声 明]},n:18pt,w:"bold");v(18pt)
      if not ug{[#t 是我在导师的指导下取得的研究成果，尽我所知，在本学位论文中，除了加以标注和致谢的部分外，不包含其他人已经发表或公布过的研究成果，也不包含我为获得任何教育机构的学位或学历而使用过的材料。与我一同工作的同事对本学位论文做出的贡献均已在论文中作了明确的说明。]}
      else{[本毕业设计（论文）是我在导师的指导下取得的研究成果，尽我所知，除了加以标注和致谢的部分外，不包含其他人已经发表或公布过的研究成果，也不包含我为获得任何教育机构的学位或学历而使用过的材料。与我一同工作的同事对本毕业设计（论文）做出的贡献均已在文中作了明确的说明。]}
      v(18pt);align(right,[#sign　　　　　年　　月　　日])
      v(48pt);cen(if ug{[使用授权声明]}else{[学位论文使用授权声明]},n:18pt,w:"bold");v(18pt)
      let term=if ug{"本文"}else{"本学位论文"}
      if ug{
        [南京理工大学有权保存本文的电子和纸质文档，可以借阅或上网公布本文的部分或全部内容，可以向有关部门或机构送交并授权其保存、借阅或上网公布本文的部分或全部内容。对于保密论文，按保密的有关规定和程序处理。]
      }else{
        [南京理工大学有权保存本学位论文的电子和纸质文档，可以借阅或上网公布本学位论文的部分或全部内容，可以向有关部门或机构送交并授权其保存、借阅或上网公布本学位论文的部分或全部内容。对于保密论文，按保密的有关规定和程序处理。]
      }
      v(18pt);align(right,[#sign　　　　　年　　月　　日])
    })
  }
  blanks()
  let pg(loc)={
    let start=query(<njust-body>).at(0,default:none)
    numbering(if start!=none and loc.page()>=start.location().page(){"1"}else{"I"},..counter(page).at(loc))
  }
  let heading-label(y)=if y==none{[]}else if y.numbering==none{y.body}else{
    [#numbering(y.numbering,..counter(heading).at(y.location())) #y.body]
  }
  let pad-page(pos)={
    let a=query(<njust-front-end>).at(0,default:none)
    let b=query(<njust-body>).at(0,default:none)
    a!=none and b!=none and pos.page()>a.location().page() and pos.page() < b.location().page()
  }
  let header=context if not pad-page(here()){
    let odd=calc.odd(here().page())
    let a=query(heading.where(level:1)).filter(j=>j.location().page()<=here().page()).at(-1,default:none)
    block(width:100%,{
      set text(font:face,size:9pt);set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
      if odd{grid(columns:(auto,1fr),column-gutter:12pt,kind,align(right,full-title))}
      else{grid(columns:(1fr,auto),column-gutter:12pt,heading-label(a),kind)}
      v(2pt);line(length:100%,stroke:.5pt)
    })
  }
  set page(..sheet,header:header,header-ascent:8mm,footer-descent:4mm,
    footer:context if not pad-page(here()){align(if calc.odd(here().page()){right}else{left},text(pg(here()),size:9pt))},numbering:none)
  set heading(numbering:chapter)
  show heading: it=>{
    let n=it.level
    let built=it.numbering==none
    set text(font:face,weight:if built or n < 4{"bold"}else{"regular"},size:if built{16pt}else{(15pt,14pt,12pt,12pt).at(n - 1,default:12pt)})
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    let gap=(18pt,12pt,6pt,0pt).at(n - 1,default:0pt)
    align(if built{center}else{left},block(above:gap,below:gap,sticky:true,it))
  }
  let kw(t,k,sep)=if k.len()>0{
    v(20pt);block({set par(first-line-indent:0pt);strong(t);k.join(sep)})
  }
  let body=nodes(slots.body)
  counter(page).update(1)
  if "abstract" in slots{title([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"，")})}
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    title([Abstract],{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,", ")})
  }
  if body.any(root){
    show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:if it.level==1{14pt}else{12pt},weight:if it.level==1{"bold"}else{"regular"})
      #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context pg(it.element.location())
    ]))
    title([目　录],outline(title:none,depth:3,indent:1em),listed:false)
  }
  if g("catalogs")==true{
    show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context pg(it.element.location())
    ]))
    title([图表目录],{
      outline(title:none,target:figure.where(kind:image))
      outline(title:none,target:figure.where(kind:table))
    })
  }
  if "symbols" in slots{title([注释表],slots.symbols)}
  [#metadata(none)<njust-front-end>];pagebreak(weak:true,to:"odd");counter(page).update(1);[#metadata(none)<njust-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans)
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(width:100%,inset:(bottom:5pt),cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    let k=items.position(root)
    let items=if appendix{
      if k==none{(heading([]),)+items}
      else if k>0{
        let pre=items.slice(0,k)
        let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
        anchor+(items.at(k),)+pre+items.slice(k+1)
      }else{items}
    }else{items}
    for x in items{
      if root(x){
        if n>0 or appendix{new()};reset();n+=1
        if appendix{
          [#metadata(n)<njust-app>]
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[（#numbering(f,i,k)）])
        x
      }
    }
  }
  series(body)
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    if g("separate_appendix")==true{
      leaf({v(1fr);cen(full-title,n:22pt,w:"bold");v(17pt);cen([附　录],n:18pt,w:"bold");v(1fr);cen(names.join("、"),n:14pt);v(1fr)})
      blanks()
      counter(page).update(1)
    }
    let xs=nodes(slots.appendix)
    series(xs,appendix:true)
  }
  if not ug and not anonymous and (doctoral or g("spine")==true){
    leaf({
      align(center,block(width:14mm,height:225mm,{
        align(center,stack(dir:ttb,spacing:1pt,..full-title.clusters().map(x=>text(x,font:zh-kai,size:12pt))))
        v(1fr)
        align(center,stack(dir:ttb,spacing:1pt,..school.clusters().map(x=>text(x,font:zh-kai,size:12pt))))
      }))
    },m:(top:37mm,bottom:35mm,x:25mm))
  }
}
