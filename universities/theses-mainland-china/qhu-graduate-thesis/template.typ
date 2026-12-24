#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let doctor=g("doctorate")==true
  let prof=g("professional")==true
  let zhdeg=if doctor{"博士"}else{"硕士"}
  let endeg=if doctor{"Doctoral Dissertation"}else{"Master Dissertation"}
  let zhheads=g("chinese_headings")==true
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let english=latin-serif
  let sheet=(paper:"a4",margin:(left:31.7mm,right:31.7mm,top:30mm,bottom:25.4mm))
  let leaf(x,fill:none)=page(..sheet,header:none,footer:none,numbering:none,fill:fill,{set par(spacing:0pt);x})
  let new()=pagebreak(weak:true)
  let cen(x,n:16pt,f:black,w:"bold",lead:4pt)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,justify:false)
    text(x,font:f,size:n,weight:w)
  }))
  let lineonly(x)=block({set par(first-line-indent:0pt);x})
  let embed(k,c)=oni-embed-pdf-pages(g(k),pages:range(1,calc.floor(calc.max(1,c))+1))
  let fields(rows)=grid(columns:(40mm,1fr),column-gutter:3mm,row-gutter:7pt,align:left+horizon,
    ..rows.map(((a,b))=>(text(a,size:15pt,font:face,weight:"bold"),
      block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),cen(b,n:15pt,f:face)))).flatten())
  let signs(a,b:"")=grid(columns:(1fr,1fr),row-gutter:5pt,[#a：#line(length:24mm,stroke:.4pt)],[#b], [日期：　　年　月　日],if b!=""{[日期：　　年　月　日]}else{[]})
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let hue=if doctor{rgb("#aa4855")}else if prof{rgb("#d3d3d3")}else{rgb("#cbecfc")}
  let color=if g("print_color")==true and not blind{hue}else{none}
  leaf({
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    grid(columns:(38mm,1fr),column-gutter:5mm,align:left+horizon,
      if blind{[] }else{image("school-seal.png",width:32mm)},
      grid(columns:(24mm,1fr),row-gutter:5pt,
        [分类号：],g("class_code"),[密　级：],g("secrecy"),[U D C：],g("udc"),[编　号：],p("document_id")))
    v(12mm)
    if blind{v(19mm)}else{align(center,image("school-name.png",width:72.4mm))}
    v(12mm);cen([#g("grade") 级攻读#(zhdeg)学位研究生毕业论文],n:22pt,f:face)
    v(14mm);cen(meta.title,n:16pt,f:face)
    v(5pt);cen(g("title_en"),n:15pt,f:english)
    v(1fr)
    align(center,block(width:86%,fields((
      ([指 导 教 师：],p("supervisor")),
      ([学 生 姓 名：],ns.join("、")),
      ([学科专业名称：],g("major")),
      ([研 究 方 向：],g("research")),
      ([学院（系、部）：],p("school")),
      ([授予学位日期：],p("award_date")),
    ))))
    if p("study_dates")!=""{v(8pt);cen([论文起止时间：#g("study_dates")],n:15pt,f:face)}
    v(8mm)
  },fill:color)
  leaf({
    if not blind{cen([Qinghai University],n:22pt,f:english)}else{v(22pt)}
    v(14pt);cen(endeg,n:22pt,f:english)
    v(36mm);cen(g("title_en",d:meta.title),n:22pt,f:english)
    v(1fr)
    set text(font:english,size:14pt)
    set par(first-line-indent:0pt,leading:8pt)
    for (tag,val) in (
      ("Supervisor",p("supervisor_en")),("Candidate",p("candidate_en")),
      ("Academic Major Applied for",g("degree_en")),("Specific Major",g("major_en")),
      ("College (Department)",p("school_en"))
    ){lineonly([#tag: #val])}
    v(1fr);cen(p("study_dates_en"),n:14pt,f:english,w:"regular")
  })

  if not blind and g("signed_pdf")!=""{embed("signed_pdf",g("signed_pages",d:1))}
  else{leaf({
    cen([独创性声明]);v(16mm)
    [本人声明所呈交的学位论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除文中已经标明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
    v(16pt);signs([学位论文作者签名])
    v(22mm);cen([学位论文版权使用授权书]);v(16mm)
    [本学位论文作者完全了解学校有关保留、使用学位论文的规定，即：学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权青海大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
    v(8pt);lineonly([本论文属于：保密□　不保密□，在#line(length:10mm,stroke:.4pt)年解密后适用本授权书。])
    v(16pt);signs([学位论文作者签名],b:[指导教师签名：#line(length:24mm,stroke:.4pt)])
  })}
  let fg(l)=query(<qhu-main>).any(x=>x.location().page()<=l.page())
  let pg(l)={
    let i=counter(page).at(l).first()
    if fg(l){str(i)}else{numbering("I",i)}
  }
  let num(..x)={
    let a=x.pos()
    if a.len()==1{[第#numbering("一",a.first())章]}
    else if not zhheads{a.map(str).join(".")}
    else if a.len()==2{[第#numbering("一",a.at(1))节]}
    else if a.len()==3{[#numbering("一",a.at(2))、]}
    else if a.len()==4{numbering("（一）",a.at(3))}
    else{numbering("1",a.last())}
  }
  let pre(k)=if k.numbering==none{[]}else{[#numbering(k.numbering,..counter(heading).at(k.location()))#h(1em)]}
  let banner()=context{
    let p=here()
    if fg(p) and not blind{
      let h1=query(heading.where(level:1)).filter(k=>k.location().page()<=p.page()).at(-1,default:none)
      let chap=if h1==none{[]}else{[#pre(h1)#h1.body]}
      grid(columns:(1fr,1fr),align:(left,right),text([青海大学#(zhdeg)学位论文],font:face,size:10.5pt),text(chap,font:face,size:10.5pt))
      v(4pt);line(length:100%,stroke:.8pt);v(-3pt);line(length:100%,stroke:.4pt)
    }
  }
  let title(x,listed:true)=heading(x,numbering:none,outlined:listed)
  set heading(numbering:num)
  show heading:k=>{
    let lv=k.level;let n=(16pt,14pt,12pt,12pt).at(lv - 1,default:12pt)
    let h=context text([#pre(k)#k.body],font:black,size:n,weight:"bold")
    block(width:100%,above:if lv<=2{24pt}else{12pt},below:if lv==1{18pt}else{6pt},sticky:true,
      if lv==1 or (zhheads and lv==2){align(center,h)}else{pad(left:if lv>=3{24pt}else{0pt},h)})
  }
  let contents=context{
    for k in query(heading).filter(x=>x.outlined and x.level<=3){
      let n=if k.level==1{14pt}else{12pt}
      block(above:6pt,link(k.location(),pad(left:if k.level==1{0pt}else{24pt},
        text([#pre(k)#k.body #box(width:1fr,repeat[.]) #pg(k.location())],font:face,size:n))))
    }
  }
  set page(..sheet,header:banner(),header-ascent:4mm,footer:context cen(pg(here()),n:10.5pt,f:english,w:"regular"),footer-descent:1.5mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    v(24pt);cen(meta.title);v(18pt);title([中文摘要])
    slots.abstract
    if meta.keywords_list.len()>0{v(20pt);lineonly([#strong[关键词：]#meta.keywords_list.join("，")])}
    new()
  }
  if "abstract-en" in slots{
    set text(font:english,lang:"en")
    v(24pt);cen(upper(g("title_en")),f:english);v(18pt)
    show heading:it=>block(width:100%,above:24pt,below:18pt,cen(it.body,f:zh-sans))
    title([Abstract]);{set par(first-line-indent:(amount:2em,all:true));slots.at("abstract-en")}
    if meta.keywords_en_list.len()>0{v(20pt);lineonly([#strong[Keywords: ]#meta.keywords_en_list.join(", ")])}
    new()
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let full="abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading)
  if full{title([目　录],listed:false);contents;new()}
  if "symbols" in slots{title([符号与缩略语]);slots.symbols;new()}
  counter(page).update(1);[#metadata(none)<qhu-main>]
  counter(heading).update(0)
  show heading.where(level:1):k=>{if k.numbering!=none{new()};k}
  let chapter(l)={
    let all=query(heading.where(level:1)).filter(x=>x.numbering!=none and x.location().page()<=l.page())
    if all.len()==0{1}else{counter(heading).at(all.last().location()).first()}
  }
  let number(sel,n)=context{
    let all=query(sel);let ref=all.at(n - 1,default:none)
    if ref==none{n}else{
      let this(l)={
        let p=query(<qhu-app>).at(0,default:none)
        if p!=none and p.location().page()<=l.page(){"A"}else{chapter(l)}
      }
      let c=this(ref.location())
      if false{n}else{[#c.#(all.slice(0,calc.min(n,all.len())).filter(x=>this(x.location())==c).len())]}
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>number(fs,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>number(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:h(2em))
  set figure(gap:6pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let translated(f,txt,lang)=context{
    if txt!=[]{
      [#metadata((loc:f.location(),text:txt))<kmust-caption-en>]
      cen([#lang #number(if lang=="Figure"{fs}else{ts},counter(if lang=="Figure"{fs}else{ts}).at(f.location()).first())#h(2em)#txt],
        n:10.5pt,f:latin-serif,w:"regular")
    }
  }
  let annotate(k)=block({
    set text(font:face,size:10.5pt)
    set par(first-line-indent:(amount:2em,all:true),leading:0pt,justify:true)
    if k.body.func()==align{k.body.body}else{k.body}
  })
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):k=>if k.body.func()==align{annotate(k)}else{translated(f,k.body,"Figure")}
    show grid:x=>{
      show block.where(above:.35em):k=>block(above:4pt,k.body)
      align(center,x)
    }
    f
  }
  let chart(f)={
    show table:t=>{
      let row=t.children.at(0,default:none)
      if row!=none and row.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let r=table.cell(colspan:row.children.len(),inset:0pt,context if here().page() > f.location().page() and f.caption!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([表 #number(ts,counter(ts).at(f.location()).first()) #f.caption.body（续）],n:10.5pt,f:face,w:"regular"))
        })
        table(columns:t.columns,table.header(r,table.hline(stroke:1.5pt),..row.children,table.hline(stroke:.6pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  show figure.where(kind:table):f=>{
    if f.caption==none or f.body.func()!=[].func(){chart(f)}
    else{
      let extra=f.body.children.last()
      show figure.caption.where(position:top):k=>[
        #k
        #{
          show block.where(above:.35em):x=>if x.body.func()!=align{translated(f,x.body,"Table")}
          extra
        }
      ]
      show block.where(above:.35em):x=>if x.body.func()==align{annotate(x)}
      chart(f)
    }
  }
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  set footnote(numbering:n=>context{
    let all=query(footnote)
    let current=all.at(n - 1,default:none)
    let i=if current==none{n}else{all.slice(0,calc.min(n,all.len())).filter(x=>x.location().page()==current.location().page()).len()}
    str(i)
  })
  slots.body
  if slots.bibliography!=none{new();title([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:5.5pt)}
  if not blind and "publications" in slots{
    new();title([作者在读期间科研成果简介])
    set text(size:10.5pt);set par(leading:5.5pt);slots.publications
  }
  if not blind and "acknowledgements" in slots{
    new();title([致　　谢])
    set text(font:zh-fangsong,size:12pt);set par(leading:4pt);slots.acknowledgements
  }
  if "appendix" in slots{
    new();[#metadata(none)<qhu-app>];title([附　　录])
    {set text(size:10.5pt);set par(leading:5.5pt)
     show heading.where(depth:1):set heading(level:2,numbering:none)
     set heading(numbering:none);slots.appendix}
  }
}
