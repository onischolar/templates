#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let named(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let phd=g("doctoral")==true
  let prof= g("professional")==true
  let deg=if phd{"博士"}else{"硕士"}
  let school="北京邮电大学"
  let single=g("single_sided")==true
  let face=latin-serif+zh-serif
  let sans=latin-sans+zh-sans
  let fs=zh-fangsong
  let sheet=(paper:"a4",margin:(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm))
  let cn(n)=numbering("一",n)
  let chapter(..xs)=if xs.pos().len()==1{[第#cn(xs.pos().first())章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c,m:(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm))=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let back()=if not single{leaf(box(width:0pt,height:0pt))}
  let under(c,f:fs,n:14pt)=block(width:100%,inset:(bottom:4pt,top:2pt),stroke:(bottom:.4pt),{
    cen(if c==""{box(width:1pt,height:1em)}else{c},n:n,font:f)
  })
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
  let recto()=if single{pagebreak(weak:true)}else{
    [#metadata(none)<bupt-before-recto>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<bupt-after-recto>]
  }
  let blank(p)=not single and query(<bupt-before-recto>).zip(query(<bupt-after-recto>)).any(((a,b))=>a.location().page() < p and p < b.location().page())
  let heading-text(h)=if h==none{[]}else if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location()))　#h.body]}
  let fm(loc)={
    let start=query(<bupt-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let folio=context if not blank(here().page()){cen(counter(page).display(fm(here())),n:10.5pt,font:latin-serif)}
  let header=context if not blank(here().page()){
    let h=query(heading.where(level:1).before(here())).at(-1,default:none)
    let own=query(heading.where(level:1)).find(x=>x.location().page()==here().page())
    let label=if calc.odd(here().page()){heading-text(if own==none{h}else{own})}else{school+(if blind{""}else{deg})+"学位论文"}
    cen(label,n:9pt);v(3pt);line(length:100%,stroke:.6pt)
  }
  let paper=if phd{"Doctoral Dissertation"}else{"Master Thesis"}
  let cat=if prof{"（专业学位）"}else{"（学术学位）"}
  let zpaper=(if blind{""}else{deg})+"学位论文"+(if blind{""}else{cat})
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  let fields(rows)=align(center,grid(columns:(34mm,1fr),row-gutter:5pt,align:left+horizon,
    ..rows.map(((x,y))=>(text(x,size:14pt,weight:"bold"),under(y,f:face))).flatten()))
  let cn-title(outer:false)={
    align(right,text([密级：#(if g("classification")==""{"公开"}else{g("classification")})],size:14pt,weight:"bold"))
    v(12pt);align(center,image("name.png",width:116mm))
    v(15pt);cen(zpaper,n:if outer{26pt}else{25pt},font:sans,w:"bold")
    v(1.4fr);cen([题目：#meta.title],n:18pt,font:sans,w:"bold")
    v(1fr)
    fields((("学　号：",named("student_id")),("姓　名：",ns.join("、")),("学科专业：",g("major")),
      ("学习方式：",g("training")),("导　师：",named("advisor")),("学　院：",named("school"))))
    v(1.3fr);cen(g("date"),n:14pt,w:"bold");v(10pt)
  }
  if g("print_cover")==true{leaf(cn-title(outer:true));back()}
  leaf(cn-title());back()
  if g("title_en")!=""{
    leaf({
      set text(lang:"en",hyphenate:false)
      align(center,grid(columns:(36mm,1fr),column-gutter:5pt,align:center+horizon,image("logo.png",width:33mm),
        cen([BEIJING UNIVERSITY OF#linebreak()POSTS AND#linebreak()TELECOMMUNICATIONS],n:22pt,font:latin-serif,w:"bold")))
      v(1fr);cen(if blind{"Thesis"}else{paper},n:24pt,font:latin-serif)
      v(1fr);cen(g("title_en"),n:18pt,font:latin-serif,w:"bold")
      v(1fr);fields((("Student ID:",named("student_id")),("Author:",named("student_en")),
        ("Subject:",g("major_en")),("Supervisor:",named("advisor_en")),("Institute:",named("school_en"))))
      v(1fr);cen(g("date_en"),n:14pt,w:"bold")
    });back()
  }
  leaf({
    cen([答辩委员会名单],font:sans,w:"bold")
    v(12pt)
    if not blind and "defense-committee" in slots{slots.at("defense-committee")}
    else{table(columns:(22mm,24mm,26mm,1fr),align:center,inset:5pt,
      [职务],[姓名],[职称],[工作单位],[主席],[],[],[],
      ..range(4).map(x=>([委员],[],[],[])).flatten(),[秘书],[],[],[],[答辩日期],table.cell(colspan:3,[#named("defense_date")]))}
  });back()
  if not blind and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
  else if not blind and "declaration" in slots{leaf(slots.declaration)}
  else{leaf({
    cen([独创性（或创新性）声明],font:sans,w:"bold")
    if not blind{[本人声明所呈交的论文是本人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢中所罗列的内容以外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得北京邮电大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。];par([申请学位论文与资料若有不实之处，本人承担一切相关责任。])}
    v(22pt);[本人签名：　　　　　　日期：]
    v(28pt);cen([关于论文使用授权的说明],font:sans,w:"bold")
    if not blind{[本人完全了解并同意北京邮电大学有关保留、使用学位论文的规定，即：北京邮电大学拥有以下关于学位论文的无偿使用权，具体包括：学校有权保留并向国家有关部门或机构送交学位论文，有权允许学位论文被查阅和借阅；学校可以公布学位论文的全部或部分内容，有权允许采用影印、缩印或其它复制手段保存、汇编学位论文，将学位论文的全部或部分内容编入有关数据库进行检索。（保密的学位论文在解密后遵守此规定）]}
    v(22pt);[本人签名：　　　　　　日期：]
    v(12pt);[导师签名：　　　　　　日期：]
  })}
  back()
  set heading(numbering:chapter)
  show heading: it=>{
    let n=it.level
    set text(size:(16pt,14pt,12pt,12pt).at(n - 1,default:12pt),font:if n>3{face}else{sans})
    set par(first-line-indent:0pt,leading:8pt,justify:false)
    align(if n==1{center}else{left},block(above:if n==2{10pt}else{0pt},below:if n==1{24pt}else if n==2{10pt}else{0pt},
      inset:(left:if n>3{2em}else{0pt}),sticky:true,it))
  }
  let section(t,c,listed:true)={recto();heading(t,numbering:none,outlined:listed);c}
  let kw(t,x)=if x.len()>0{v(12pt);strong(t);x.join("；")}
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let body=nodes(slots.body)
  set page(..sheet,header:header,header-ascent:10.4mm,footer:folio,footer-descent:7.9mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    section([摘　要],{set text(size:14pt);set par(leading:6pt,spacing:6pt);slots.abstract;kw([关键词：],meta.keywords_list)})
  }
  if "abstract-en" in slots{
    set text(lang:"en")
    section([ABSTRACT],{set text(size:14pt);set par(leading:6pt,spacing:6pt);slots.at("abstract-en");kw([KEY WORDS: ],meta.keywords_en_list)})
  }
  if body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:if it.level==1{sans}else{face})#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fm(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    section([目　录],outline(title:none,indent:2em,depth:3),listed:false)
  }
  if "symbols" in slots{section([符号说明],slots.symbols)}
  recto();counter(page).update(1);[#metadata(none)<bupt-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Table"}else{"Figure"}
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
          block(width:100%,inset:(bottom:5pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body],n:10.5pt))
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
    for x in items{
      if root(x){
        recto();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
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
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    series(if xs.any(root){xs}else{(heading([]),)+xs},appendix:true)
  }
  if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if "publications" in slots or "achievements-blind" in slots{
    section([攻读学位期间取得的“创新成果”目录],if blind{slots.at("achievements-blind",default:[])}else{slots.at("publications",default:[])})
  }
  if blind or "biography" in slots{
    section([作者学习经历],if blind{[]}else{slots.biography})
  }
}
