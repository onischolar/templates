#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25mm,bottom:20mm,inside:25mm,outside:20mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0, -2) + zh-sans
  let phd=meta.at("doctoral",default:false)==true
  let prof=meta.at("professional",default:false)==true
  let deg=if phd{"博士"}else{"硕士"}
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)={
    let a=xs.pos()
    if a.len()==1{[第#a.first()章#h(1em)]}else{[#numbering("1.1",..a)#h(1em)]}
  }
  let split-caption(c)={
    let before=[];let after=none
    for x in (if c.func()==[].func(){c.children}else{(c,)}){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let root(x)=x.func()==heading and {let lv=x.fields().at("level",default:auto);if lv==auto{x.fields().at("depth",default:1)==1}else{lv==1}}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let back()=leaf(box(width:0pt,height:0pt))
  let blank(loc)=query(<cpu-end>).any(x=>x.location().page()==loc.page()-1) and query(<cpu-start>).any(x=>x.location().page()==loc.page()+1)
  let on-body(loc)={
    let start=query(<cpu-body>).at(0,default:none)
    start!=none and loc.page()>=start.location().page()
  }
  let fmt(loc)=if on-body(loc){"1"}else{"I"}
  let folio=context if not blank(here()){cen(counter(page).display(fmt(here())),n:10.5pt,font:latin-serif)}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  let cover-fields(xs)=align(center,block(width:74%,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    set text(size:14pt)
    grid(columns:(8.3em,1fr),row-gutter:8pt,column-gutter:6pt,align:left+horizon,
      ..xs.map(((k,v))=>(k,block(width:100%,inset:(bottom:3pt),stroke:(bottom:.55pt),[#v]))).flatten())
  }))
  let equiv=not phd and not prof and g("equivalent")==true
  let team=g("organized_project")==true and not equiv
  if anonymous{
    leaf({
      v(28mm)
      cen(deg+(if prof{"专业"}else{"学术"})+"学位论文",n:28pt,font:sans,w:"bold")
      v(1fr)
      cover-fields((("所在院部名称",""),(if prof{"专业领域名称"}else{"二级学科名称"},g("major")),
        (if prof{"专业领域代码"}else{"二级学科代码"},g("major_code")),("论文研究方向",g("research")),
        ("论文中文题目",meta.title)))
      v(1fr);cen(g("date"),n:14pt);v(12mm)
    })
  }else{
    leaf({
      align(right,if equiv{[单位代码：10316#linebreak()入学年月：#g("admission")]}else{[学号：#p("student_id")]})
      v(7mm)
      align(center,grid(columns:(22mm,100mm),align:center+horizon,column-gutter:5mm,
        image("seal.jpg",width:22mm),image("wordmark.png",width:100mm)))
      if team{v(7pt);cen([有组织科研项目],n:18pt,font:sans,w:"bold")}
      v(9mm)
      cen(text([#deg 学 位 论 文],tracking:3pt),n:29pt,font:sans,w:"bold")
      v(5pt);cen(if equiv{[（同等学力申请硕士学位）]}else if prof{[（专业学位）]}else{[（学术学位）]},n:14pt,font:sans)
      v(10mm);cen(meta.title,n:20pt,font:sans,w:"bold")
      if g("title_en")!=""{v(11pt);cen(g("title_en"),n:16pt,font:latin-serif,w:"bold")}
      v(1fr)
      let specific=if team{(("项目负责人",g("project_lead")),("导师组成员",g("project_team")),("学科专业",g("major")))}
      else if prof{(("校内导师",p("advisor")),("校外导师",p("coadvisor")),("基地名称",p("base_name")),("专业领域",g("major")))}
      else{(("指导教师",p("advisor")),("学科专业",g("major")),("协作指导",p("coadvisor")))}
      cover-fields((("学生姓名",author),..specific,("院部名称",p("department")),("毕业时间",g("date"))))
      v(1fr)
    })
  }
  back()
  if not anonymous and g("print_spine")==true{
    leaf(align(center+horizon,{
      let fs=calc.min(14pt,510pt/calc.max(1,meta.title.clusters().len()))
      let flow(t,f,n)=stack(dir:ttb,spacing:0pt,..t.clusters().map(ch=>box(height:n,text(ch,size:n,font:f,top-edge:1em,bottom-edge:0pt))))
      block(height:217mm,width:20mm,align(center,{
        flow("论文题目",face,12pt);v(1fr);flow(meta.title,zh-sans,fs);v(1fr);flow("中国药科大学",face,12pt)
      }))
    }));back()
  }
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(20mm);cen([原 创 性 声 明],n:18pt,font:sans,w:"bold");v(25pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，遵照严肃求实的科学精神，独立进行研究工作所取得的成果。论文中除已注明引用和致谢的内容外，不包含其他个人或集体已经发表或撰写过的研究成果。对论文研究做出贡献的个人或集体，均在论文中作了明确声明并表示了谢意。本声明的法律责任由本人承担。]
      v(24pt);[论文作者亲笔签名：　　　　　　　　　　　　日期：　　　　　　]
      v(50pt);cen([学位论文版权使用授权书],n:18pt,font:sans,w:"bold");v(25pt)
      [本人完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的印刷件和电子版，允许论文被查阅和借阅。本人授权中国药科大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等其他复制手段保存和汇编本学位论文。]
      parbreak();[（保密论文在解密后适用本授权书）]
      v(24pt);[学位论文作者亲笔签名：　　　　　　　　　年　月　日]
      parbreak();[导师亲笔签名：　　　　　　　　　　　　　年　月　日]
    })}
    back()
    if g("ai_pdf")!=""{oni-embed-pdf-pages(g("ai_pdf"),pages:(1,))}
    else{leaf({
      v(20mm);cen([人工智能技术辅助研究与写作承诺书],n:18pt,font:sans,w:"bold");v(27pt)
      [本学位论文　#(if g("ai_status")=="未使用"{"☑"}else{"□"})　未使用人工智能技术辅助研究与写作]
      parbreak();[本学位论文　#(if g("ai_status")=="使用"{"☑"}else{"□"})　使用人工智能技术辅助研究与写作，并作以下承诺：]
      parbreak();[本论文由本人独立完成，未使用人工智能技术修改或伪造原始数据、篡改实验结果等违反学术道德与学术规范的行为。对于使用人工智能技术生成的内容，本人已对其进行全面的人工审查与核实，并按照国家有关规定对相关内容进行明确标识与说明，本人对论文的真实性、准确性和学术规范性承担完全责任。]
      v(28pt);[学位论文作者亲笔签名：　　　　　　　　　年　月　日]
    })}
    back()
    if g("committee_pdf")!=""{oni-embed-pdf-pages(g("committee_pdf"),pages:(1,))}
    else{leaf({
      v(15mm);cen([学位论文公开评阅人和答辩委员会名单],n:18pt,font:sans,w:"bold")
      v(23pt);cen([公开评阅人名单],n:14pt,font:sans,w:"bold");v(9pt)
      slots.at("public-reviewers",default:grid(columns:(1fr,1fr,1fr),align:center,[姓名],[职称],[单位]))
      v(27pt);cen([答辩委员会名单],n:14pt,font:sans,w:"bold");v(9pt)
      slots.at("defense-committee",default:grid(columns:(auto,1fr,1fr,1fr),row-gutter:12pt,align:center,
        [],[姓名],[职称],[单位],[主席],[],[],[],[委员],[],[],[],[秘书],[],[],[]))
    })}
    back()
  }
  set heading(numbering:chapter,supplement:[章])
  show heading: it=>{
    let l=it.level
    set text(font:sans,weight:"bold",size:(16pt,14pt,12pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(inset:(left:if l>=4{2em}else{0pt}),above:if l==1{14pt}else{8pt},below:if l==1{12pt}else{6pt},sticky:true,it))
  }
  let header=context if not blank(here()){
    let hh=if calc.odd(counter(page).get().first()){[#deg#text("研究生学位论文")]}else{meta.title}
    move(dy:3mm,block(width:100%,stack(dir:ttb,spacing:2pt,cen(hh,n:9pt),line(length:100%,stroke:.75pt))))
  }
  let recto()={
    [#metadata(none)<cpu-end>];pagebreak(weak:true,to:"odd");[#metadata(none)<cpu-start>]
  }
  let next()=pagebreak(weak:true)
  let title(t,c,listed:true)={
    next();heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(16pt)
    block({set par(first-line-indent:0pt);text([#tag],font:sans,weight:"bold");x.join(sep)})
  }
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let body=nodes(slots.body)
  set page(..sheet,header:header,header-ascent:12mm,footer:folio,footer-descent:6.08mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots or "abstract-en" in slots or body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#box(width:1fr,it.fill)
      #context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    title([目录],outline(title:none,depth:calc.min(5,calc.max(2,meta.at("toc_depth",default:3))),indent:1em))
    if "abstract" in slots{
      show heading.where(numbering:none):it=>cen(it.body,n:16pt,font:sans,w:"bold")
      title([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"，")})
    }
    if "abstract-en" in slots{
      show heading.where(numbering:none):it=>cen(it.body,n:16pt,font:latin-serif,w:"bold")
      set text(font:latin-serif,lang:"en")
      title([ABSTRACT],{slots.at("abstract-en");kw([Key words: ],meta.keywords_en_list,", ")})
    }
    if "symbols" in slots{title([缩略语],slots.symbols)}
  }
  next()
  counter(page).update(1)
  [#metadata(none)<cpu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:9.5pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Table"}else{"Fig"}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,font:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,font:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,font:face))
        })
        table(columns:(1fr,)*n,
          table.header(repeat,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:1pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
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
    let first=if appendix{items.position(root)}else{none}
    for (idx,x) in items.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        next();reset()
        let intro=not appendix and n==0 and x.body in ([前言],[绪论],[前　言],[绪　论])
        if not intro{n+=1}
        if appendix{
          let prefix=if idx==first{items.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          counter(heading).update(n - 1)
          let h=if x.body in ([],[ ]){heading([附录 #numbering("A",n)],numbering:none)}else{heading(x.body,numbering:n=>[附录 #numbering("A",n)],supplement:[节])}
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
          {set heading(numbering:(..xs)=>numbering("A.1",..xs.pos()));set figure(numbering:k=>numbering("A-1",n,k));show figure.where(kind:image):set figure(supplement:[附图]);show figure.where(kind:table):set figure(supplement:[附表]);set math.equation(numbering:k=>[（#numbering("A-1",n,k)）]);prefix.join()}
        }else if intro{
          let h=heading(x.body,numbering:none)
          let tag=x.at("label",default:none);if tag==none{h}else{[#h#tag]}
        }else{x}

      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if n==0{none}else if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>if n==0{numbering("1",k)}else{numbering(if appendix{"A-1"}else{"1-1"},i,k)})
        show figure.where(kind:image):set figure(supplement:if appendix{[附图]}else{[图]})
        show figure.where(kind:table):set figure(supplement:if appendix{[附表]}else{[表]})
        set math.equation(numbering:k=>if n==0{[（#k）]}else{[（#numbering(if appendix{"A-1"}else{"1-1"},i,k)）]})
        x
      }
    }
  }

  if "preface" in slots{title([前言],slots.at("preface"))}
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    series(if xs.any(root){xs}else{(heading([]),)+xs},appendix:true)
  }
  
  if not anonymous and "publications" in slots{title([攻读学位期间取得的创新性成果目录],slots.publications)}
  if anonymous and "blind-achievements" in slots{title([攻读学位期间取得的学术成果],slots.at("blind-achievements"))}
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
}
