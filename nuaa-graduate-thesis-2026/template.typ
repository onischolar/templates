#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let doctoral=g("doctoral")==true
  let prof=g("professional")==true
  let level=if doctoral{"博士"}else{"硕士"}
  let category=if prof{"专业学位"}else{"学术学位"}
  let school="南京航空航天大学"
  let face=latin-serif+zh-serif
  let sans=zh-sans+latin-sans
  let sheet=(paper:"a4",margin:(left:30mm,right:28mm,top:33mm,bottom:33mm))
  let cn(n)=numbering("一",n)
  let chapter(..xs)=if xs.pos().len()==1{[第#cn(xs.pos().first())章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let new()=pagebreak(weak:true)
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let named(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
  if g("spine_only")==true and not blind{
    page(paper:"a4",margin:(x:40mm,y:40mm),numbering:none,{
      set text(font:zh-fangsong,size:if doctoral{15pt}else{12pt},top-edge:1em,bottom-edge:0pt)
      let vertical(s,c)=align(center,grid(columns:(auto,)*calc.max(1,calc.ceil(s.clusters().len()/c)),column-gutter:4pt,
        ..s.clusters().chunks(c).map(xs=>stack(dir:ttb,spacing:0pt,..xs))))
      vertical(meta.title,18)
      v(1fr);vertical(school+ns.join("、")+g("date"),18)
    })
    return
  }
  leaf({
    set par(first-line-indent:0pt,justify:false,leading:6pt)
    grid(columns:(1fr,1fr),row-gutter:7pt,
      [中图分类号：#g("class_code")],[论文编号：#named("serial")],[学科分类号：#g("subject_code")],[])
    v(1fr);cen(category+level+"学位论文",n:36pt)
    v(1fr);cen(meta.title,n:26pt,font:sans,w:"bold");v(1.2fr)
    let rows=(("研究生姓名",ns.join("、")),(if prof{"专业类别"}else{"学科专业"},g("major")),
      (if prof{"专业领域"}else{"研究方向"},if prof{g("professional_research")}else{g("research")}),
      ("指导教师",named("advisor")),
      ..(if named("coadvisor")!=""{(("联合指导教师",named("coadvisor")),)}else{()}),
      ..(if prof and named("industry_advisor")!=""{(("行业导师",named("industry_advisor")),)}else{()}))
    pad(left:81pt,grid(columns:(126pt,1fr),row-gutter:8pt,align:left+top,
      ..rows.map(((a,b))=>(text(a,size:16pt),text(b,size:16pt))).flatten()))
    v(1fr)
    if not blind{cen(school,n:22pt,font:zh-kai,w:"bold");v(9pt);cen([研究生院　#g("college")],n:14pt)}
    v(9pt);cen(g("date"),n:14pt)
  })
  if "abstract-en" in slots or g("title_en")!=""{
    leaf({
      set text(lang:"en",font:latin-serif,hyphenate:false)
      if not blind{
        cen([Nanjing University of Aeronautics and Astronautics],n:13pt,font:latin-serif)
        cen([The Graduate School],n:13pt,font:latin-serif)
        cen(g("college_en"),n:13pt,font:latin-serif)
      }
      v(1.4fr);cen(g("title_en"),n:22pt,font:latin-serif,w:"bold")
      v(1fr);cen(if doctoral{[A Dissertation in]}else{[A Thesis in]},n:13pt)
      cen(g("major_en"),n:13pt);v(9pt)
      if not blind{
        cen([by],n:13pt);cen(g("student_en"),n:13pt);v(9pt)
        cen([Advised by],n:13pt);cen(g("advisor_en"),n:13pt)
        if g("coadvisor_en")!=""{cen(g("coadvisor_en"),n:13pt)}
      }
      v(1fr);cen([Submitted in Partial Fulfillment#linebreak()of the Requirements#linebreak()for the Degree of#linebreak()#(if doctoral{"Doctor"}else{"Master"}) of #g("degree_type_en")],n:13pt)
      v(1fr);cen(g("date_en"),n:13pt)
    })
  }
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen([独创性声明],n:16pt,font:sans,w:"bold");v(16pt)
      [本人声明所呈交的#level 学位论文是本人在导师指导下进行的研究工作及取得的研究成果。除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得南京航空航天大学或其他教育机构的学位或证书而使用过的材料。]
      v(16pt);[研究生签名：　　　　　　　　　日期：]
      v(27pt);cen([使用授权声明],n:16pt,font:sans,w:"bold");v(16pt)
      [本人完全了解南京航空航天大学有关保留、使用学位论文的规定，即学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权南京航空航天大学可以将本学位论文的全部内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。]
      v(16pt);[研究生签名：　　　　　导师签名：　　　　　日期：]
    })}
  }
  let f(loc)={
    let z=query(<nuaa-grad-body>).at(0,default:none)
    if z!=none and loc.page()>=z.location().page(){"1"}else{"i"}
  }
  let footer=context align(right,text(counter(page).display(f(here())),font:face,size:10.5pt))
  let head=context {
    cen(if calc.odd(counter(page).get().first()){
      if blind{level+"学位论文"}else{school+level+"学位论文"}
    }else{meta.title},n:10.5pt)
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let n=it.level
    set text(font:sans,size:(15pt,14pt,12pt,12pt).at(n - 1,default:12pt),weight:"bold")
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    align(if n==1{center}else{left},block(above:if n==1{30pt}else{10pt},below:if n==1{30pt}else{10pt},sticky:true,it))
  }
  let section(t,body,listed:true)={new();heading(t,numbering:none,outlined:listed);body}
  let body=nodes(slots.body)
  let kw(t,x,sep)=if x.len()>0{v(10pt);par([#strong(t)#x.join(sep)])}
  set page(..sheet,header:head,header-ascent:7mm,footer:footer,footer-descent:7mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{section([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"，")},listed:false)}
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    new();cen([ABSTRACT],n:14pt,font:latin-serif,w:"bold");v(12pt)
    slots.at("abstract-en");kw([Key Words: ],meta.keywords_en_list,", ")
  }
  if body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(f(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    section([目　录],outline(title:none,depth:3,indent:2em),listed:false)
    section([图清单],outline(title:none,target:figure.where(kind:image)),listed:false)
    section([表清单],outline(title:none,target:figure.where(kind:table)),listed:false)
  }
  if "symbols" in slots{section([注释表],slots.symbols,listed:false)}
  new();counter(page).update(1);[#metadata(none)<nuaa-grad-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(width:100%,inset:(bottom:5pt),cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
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
        new();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A.1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:0pt))
  }
  if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if (not blind and "publications" in slots) or (blind and "achievements-blind" in slots){
    section([在学期间的研究成果及发表的学术论文],if blind{slots.at("achievements-blind")}else{slots.publications})
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    series(xs,appendix:true)
  }
}
