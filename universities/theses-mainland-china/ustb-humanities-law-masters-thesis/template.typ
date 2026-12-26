#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("[1]"))
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let duplex=meta.at("duplex",default:true)
  let margin=if duplex{(top:30mm,bottom:20mm,inside:40mm,outside:30mm)}else{(top:30mm,bottom:20mm,left:40mm,right:30mm)}
  let sheet=(paper:"a4",margin:margin)
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)=if xs.pos().len()==1{numbering("1",xs.pos().first())}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.at("depth",default:1)==1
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
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:6pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let back()=if duplex{leaf(box(width:0pt,height:0pt))}
  let phd=false
  let eng=false
  let degree=if phd{"博士"}else{"硕士"}
  let heading-school="北京科技大学"+degree+"学位论文"
  let named-title=[#meta.title#if g("subtitle")!=""{linebreak();[——#g("subtitle")]}]
  let english-title=[#g("title_en")#if g("subtitle_en")!=""{linebreak();[——#g("subtitle_en")]}]
  let centered(x)=cen(x,n:14pt)
  let note(k)=slots.at(k,default:[])
  let on-body(loc)={
    let start=query(<ustb-body>).at(0,default:none)
    start!=none and loc.page()>=start.location().page()
  }
  let fmt(loc)=if on-body(loc){"1"}else{"I"}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:11pt,justify:true)
  let line-field(x)=block(width:100%,inset:(bottom:4pt),stroke:(bottom:.45pt),[#x])
  let fields(rows,n:15pt,value-left:false)=align(center,block(width:85%,grid(columns:(7em,1fr),column-gutter:6pt,row-gutter:14pt,align:if value-left{(right+top,left+top)}else{auto},
    ..rows.map(((k,v))=>(text(k,font:face,size:n),line-field(if value-left {set par(first-line-indent:0pt,justify:false);text([#v],size:n)} else {text([#v],size:n)}))).flatten())))
  leaf({
    align(right,block(width:46%,grid(columns:(auto,1fr),column-gutter:3pt,row-gutter:8pt,
      strong[密　　　　级：],line-field(p("classification")),strong[加密论文编号：],line-field([]))))
    v(1.25fr)
    cen([#text([论文题目：],size:15pt)#named-title],n:18pt,w:"bold")
    v(1.4fr)
    fields((("学　　号：",p("student_id")),("研 究 生：",author),("专业名称：",g("major"))),value-left:true)
    v(1fr);cen(p("date"),n:15pt)
  });back()
  if not anonymous{
    leaf({
      cen(named-title,n:18pt,w:"bold");v(1fr);cen(english-title,n:18pt,font:latin-serif,w:"bold")
      v(1fr)
      centered([研究生：#author#linebreak()指导教师：#p("advisor")#linebreak()北京科技大学文法学院#linebreak()北京100083，中国])
      v(1fr)
      centered([#(if phd{"Doctor"}else{"Master"}) Degree Candidate: #p("student_en")#linebreak()
        Supervisor: #p("advisor_en")#linebreak()School of Humanities and Social Science#linebreak()
        University of Science and Technology Beijing#linebreak()
        30 Xueyuan Road, Haidian District#linebreak()Beijing 100083, P.R. CHINA])
      v(1fr)
    });back()
    leaf({
      grid(columns:(auto,1fr,auto,1fr),column-gutter:7pt,row-gutter:7pt,
        [中图分类号：],line-field(g("class_code")),[学校代码：],line-field([10008]),
        [U　D　C：],line-field(g("udc")),[密　　级：],line-field(p("classification")))
      v(1fr);cen(heading-school,n:18pt,w:"bold")
      if eng{cen([（专业学位）],n:15pt,w:"bold")}
      v(1fr)
      fields(((if eng{"题　目："}else{"论文题目："},named-title),("研 究 生：",author),
        ("指导教师：",[#p("advisor")　单位：#p("advisor_org")　职称：#p("advisor_title")]),
        ("指导小组成员：",p("group_one")),("",p("group_two"))),n:14pt)
      v(1fr);[论文提交日期：#p("date")];v(10pt);[学位授予单位：北 京 科 技 大 学]
      v(.3fr)
    });back()
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(15pt,14pt,14pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{18.4pt}else{11.5pt},below:11.5pt,sticky:true,it))
  }
  let recto()=if duplex{pagebreak(weak:true,to:"odd")}else{pagebreak(weak:true)}
  let new()=pagebreak(weak:true)
  let section-break()=if duplex{
    [#metadata(none)<ustb-law-tail>]
    recto()
  }else{new()}
  let start-page()=[#metadata(none)<ustb-law-start>]
  let blank-page(pn)=duplex and query(<ustb-law-tail>).any(e=>e.location().page()==pn - 1) and query(<ustb-law-start>).any(e=>e.location().page()==pn + 1) and not query(<ustb-law-start>).any(e=>e.location().page()==pn)
  let folio(fmt)=context if not blank-page(here().page()){cen(counter(page).display(fmt),n:9pt)}
  let title(t,c,listed:true)={section-break();start-page();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep)=if x.len()>0{v(1em);block({set par(first-line-indent:0pt);strong(tag);x.join(sep)})}
  let body=nodes(slots.body)
  let running=context{
    set par(spacing:6pt)
    let f=here().page()
    if blank-page(f){return}
    cen(if calc.odd(f){heading-school}else{meta.title},n:10.5pt);v(2pt);line(length:100%,stroke:.4pt)
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  set page(..sheet,header:running,header-ascent:15mm,footer:folio("I"),footer-descent:5mm,numbering:"I")
  counter(page).update(1)
  if "abstract" in slots{title([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
  if "abstract-en" in slots{
    let en-matter={cen(english-title,n:15pt,font:latin-serif,w:"bold");heading([ABSTRACT],numbering:none)
      slots.at("abstract-en");kw([Key Words: ],meta.keywords_en_list,"; ")}
    section-break();start-page();en-matter
  }
  if "preface" in slots{
    let matter={heading([序],numbering:none);note("preface")}
    section-break();start-page();matter
  }
  if body.any(root){
    let matter={heading([目　录],numbering:none,outlined:false);outline(title:none,depth:if eng{4}else{3},indent:2em)}
    section-break();start-page();matter
  }
  if g("catalogs")==true{title([插图和附表清单],{
    outline(title:none,target:figure.where(kind:image))
    outline(title:none,target:figure.where(kind:table))
  })}
  if "symbols" in slots{title([符号清单],slots.symbols)}
  if "abstract" in slots or "abstract-en" in slots or "preface" in slots or body.any(root){section-break()}
  set page(footer:folio("1"),numbering:"1")
  counter(page).update(1);[#metadata(none)<ustb-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Tab."}else{"Fig."}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold")
      cen([#english #n#h(.5em)#en],n:10.5pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold")
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=it.columns.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          let number=numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))
          cen([表#number（续）],n:10.5pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold")
          if f.caption!=none and split-caption(f.caption.body).last()!=none{
            cen([Tab. #number Cont],n:10.5pt,font:latin-serif,w:"bold")
          };v(5pt,weak:false)
        })
        table(columns:it.columns,align:it.align,
          table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(supplement:[式],number-align:right)

  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        if n>0 or appendix{section-break()};start-page();reset();n+=1
        if appendix{
          let h=heading([附录#numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A-1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],{
      let all=slots.bib_entries.sorted(key:e=>e.at("order",default:e.index))
      let z=all.filter(e=>e.lang=="zh")
      let other=all.filter(e=>e.lang!="zh")
      let entries(xs)={
        set par(first-line-indent:0pt,leading:7pt,spacing:11pt)
        for e in xs {
          let c=block(above:0pt,below:0pt,e.body)
          if e.target==none{c}else{[#c#label(e.target)]}
        }
      }
      if all.len()==0{render-bib(slots.bibliography,size:12pt,leading:7pt,entry-spacing:11pt)}
      else{
        {set par(first-line-indent:0pt,leading:7pt,spacing:11pt);(slots.at("bib_manual", default: none))}
        if slots.bib_entries.any(e=>e.label!=none){oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:7pt,entry-spacing:11pt)}else{
          if z.len()>0{strong([一、中文类]);entries(z)}
          if other.len()>0{strong([二、外文类]);entries(other)}
        }
      }
    })
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let first=xs.position(root)
    if first==none{title([附　录],[]);reset();series(xs,appendix:true)}
    else{
      let prefix=xs.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      series((xs.at(first),)+prefix+xs.slice(first+1),appendix:true)
    }
  }
  let bio-next="publications" in slots or "biography" in slots or "achievements-blind" in slots
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)} else if anonymous and body.any(root){title([致谢],[])}
  if bio-next and (not anonymous or "achievements-blind" in slots){
    title([作者简历及在学研究成果],if anonymous{note("achievements-blind")}else{
      if "biography" in slots{slots.biography};if "publications" in slots{slots.publications}
    })
  }
  if not anonymous{
    if g("statement_pdf")!=""{section-break();start-page();oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{
      title([独创性说明],{
        set par(spacing:6pt)
        [本人声明所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得北京科技大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
        v(15pt);[作 者 签 名：　　　　　　　 日期：　　　年　　月　　日]
      })
    }
    let spine-next=g("spine")==true
    if g("authorization_pdf")!=""{section-break();start-page();oni-embed-pdf-pages(g("authorization_pdf"),pages:(1,))}
    else{
      title([关于论文使用授权的说明],{
        set par(spacing:6pt)
        [本人完全了解北京科技大学有关保留、使用学位论文的规定，即：学校有权保留送交论文的复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容，可以采用影印、缩印或其它复制手段保存论文。]
        v(7pt);[（保密的论文在解密后应遵循此规定）]
        v(15pt);[签 名：　　　　 导师签名：　　　　 日 期：　　　　 ]
      })
    }
    if g("dataset_pdf")!=""{section-break();start-page();oni-embed-pdf-pages(g("dataset_pdf"),pages:(1,))}
    else if "dataset" in slots{title([学位论文数据集],text(note("dataset"),size:10.5pt))}
    if spine-next{section-break();start-page();leaf({
      set text(font:zh-serif,weight:"bold",size:16pt,top-edge:1em,bottom-edge:0pt)
      let vertical(x)=stack(dir:ttb,spacing:0pt,..x.clusters())
      v(20mm);align(center,grid(columns:(auto,)*calc.max(1,calc.ceil(meta.title.clusters().len()/20)),column-gutter:5pt,..meta.title.clusters().chunks(20).map(a=>vertical(a.join()))));v(1fr);align(center,grid(columns:(auto,)*calc.max(1,calc.ceil(author.clusters().len()/12)),column-gutter:5pt,..author.clusters().chunks(12).map(a=>vertical(a.join()))))
      v(1fr);align(center,vertical("北京科技大学"));v(30mm)
    })}
  }
}
