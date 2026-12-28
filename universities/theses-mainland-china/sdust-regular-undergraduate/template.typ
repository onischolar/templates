#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let p(k)=if meta.is_blind{""}else{g(k)}
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif.slice(0,-2)+zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let english=latin-serif
  let paper=(paper:"a4",margin:(left:30mm,right:30mm,top:25mm,bottom:25mm))
  let leaf(x,header:none)=page(..paper,header:header,header-ascent:4mm,footer:none,numbering:none,{set par(spacing:0pt);x})
  let new()=pagebreak(weak:true)
  let cen(x,n:22pt,f:black,w:"bold",lead:1pt)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,justify:false)
    text(x,font:f,size:n,weight:w)
  }))
  let plain(x)=block({set par(first-line-indent:0pt);x})
  let dash(a,b)={
    if not meta.is_blind{
      set text(font:face,size:9pt)
      set par(first-line-indent:0pt)
      grid(columns:(1fr,1fr),column-gutter:5pt,align:(left,right),a,b)
    }
  }
  let bar(b)=dash([山东科技大学毕业设计（论文）],b)
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("1"))
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  leaf({
    if meta.is_blind{v(45mm)}else{align(center,image("sdust-school.jpg",width:150mm))}
    v(10mm);cen([本科毕业设计（论文）],n:26pt)
    v(14mm);cen(meta.title,lead:8pt)
    if g("title_en")!=""{v(5pt);cen(g("title_en"),n:16pt,f:english,w:"regular",lead:4pt)}
    v(1fr)
    let fields=(([学　　院：],p("school")),([专业班级：],p("major_class")),([姓　　名：],names.join("、")),
      ([学　　号：],p("student_id")),([指导教师：],p("supervisor")),([完成日期：],p("date")))
    align(center,block(width:111mm,grid(columns:(32mm,1fr),column-gutter:3pt,row-gutter:11pt,align:left+horizon,
      ..fields.map(((k,x))=>(text(k,font:face,size:16pt),
        block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),cen(x,n:16pt,f:face,w:"regular",lead:4pt)))).flatten())))
    v(8mm)
    if not meta.is_blind{cen([教务处制],n:14pt,f:face,w:"regular")}
    v(2mm)
  })
  if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))}
  else{leaf({
    let sig=n=>line(length:n,stroke:.35pt)
    set text(font:latin-serif.slice(0,-2)+zh-kai,size:14pt)
    set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt)
    v(16pt);cen([学位论文原创性声明]);v(18pt)
    [本人呈交给山东科技大学的学位论文，除所列参考文献和世所公认的文献外，全部是本人攻读学位期间在导师指导下的研究成果。除文中已经标明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
    parbreak();[若有不实之处，本人愿意承担相关法律责任。]
    v(18pt);align(right,block(width:124mm,grid(columns:(1fr,1fr),align:(left,left),[本人签名：#sig(18mm)],[日 期：　年　月　日])))
    v(45pt);cen([学位论文使用授权声明]);v(18pt)
    [本人完全了解山东科技大学有关保留、使用学位论文的规定，同意本人所撰写的学位论文的使用授权按照学校的管理规定处理。]
    parbreak();[作为申请学位的条件之一，学校有权保留学位论文并向国家有关部门或其指定机构送交论文的电子版和纸质版；有权将学位论文的全部或部分内容编入有关数据库发表，并可以以电子、网络及其他数字媒体形式公开出版；允许学校档案馆和图书馆保留学位论文的纸质版和电子版，可以使用影印、缩印或扫描等复制手段保存和汇编学位论文；为教学和科研目的，学校档案馆和图书馆可以将公开的学位论文作为资料在档案馆、图书馆等场所或在校园网上供校内师生阅读、浏览。]
    parbreak();[（保密的学位论文在解密后适用本授权）]
    v(18pt)
    grid(columns:(1fr,1fr),row-gutter:9pt,[作者签名：#sig(27mm)],[导师签名：#sig(27mm)],
      [日　　期：　年　月　日],[日　　期：　年　月　日])
  },header:bar([声明]))}
  let num(..x)={
    let a=x.pos()
    if a.len()==1{[第 #a.first() 章]}else{a.map(str).join(".")}
  }
  let pre(k)=if k.numbering==none{[]}else{[#numbering(k.numbering,..counter(heading).at(k.location()))#h(.7em)]}
  let main(l)=query(<sdust-main>).any(x=>x.location().page()<=l.page())
  let pg(l)={
    let n=counter(page).at(l).first()
    if main(l){str(n)}else{numbering("I",n)}
  }
  let tag=x=>[#metadata(x)<sdust-head>]
  let head()=context{
    let pg=here().page()
    if main(here()){
      let chap=query(heading.where(level:1)).filter(x=>x.location().page()<=pg).at(-1,default:none)
      bar(if chap==none{[]}else{[#pre(chap)#chap.body]})
    }else{
      let right=query(<sdust-head>).filter(x=>x.location().page()<=pg)
      bar(if right.len()==0{[]}else{right.last().value})
    }
  }
  let title(x,listed:true)=heading(x,numbering:none,outlined:listed)
  set heading(numbering:num)
  show heading:k=>{
    let lv=k.level
    let h=context {
      let special=k.numbering==none or query(<sdust-app>).any(q=>q.location().page()<=k.location().page())
      text([#pre(k)#k.body],font:black,size:if lv==1 and special{22pt}else{(16pt,14pt,12pt).at(lv - 1,default:12pt)},weight:"bold")
    }
    block(width:100%,above:10pt,below:10pt,sticky:true,if lv==1{align(center,h)}else{h})
  }
  set page(..paper,header:head(),header-ascent:4mm,
    footer:context cen(pg(here()),n:9pt,f:english,w:"regular"),footer-descent:3mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    tag([摘要]);v(12mm);cen([摘　要]);v(10pt);slots.abstract
    if meta.keywords_list.len()>0{v(12pt);[ #strong[关键词]：#meta.keywords_list.join("；")]}
    new()
  }
  if "abstract-en" in slots{
    tag([ABSTRACT]);v(12mm);cen([ABSTRACT],f:english);v(10pt)
    {set text(font:english,lang:"en");slots.at("abstract-en")
     if meta.keywords_en_list.len()>0{v(12pt);[#strong[KEY WORDS]: #meta.keywords_en_list.join("; ")]}}
    new()
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let full="abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading)
  if full{
    tag([目录]);v(12mm);title([目　录],listed:false)
    context for h in query(heading).filter(x=>x.outlined and x.level<=3){
      block(above:6pt,link(h.location(),pad(left:(h.level - 1)*21pt,
        text([#pre(h)#h.body #box(width:1fr,repeat[.]) #pg(h.location())],font:face,
          size:if h.level==1{14pt}else{12pt},weight:if h.level==1{"bold"}else{"regular"}))))
    }
    new()
  }
  counter(page).update(1);[#metadata(none)<sdust-main>]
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
        let p=query(<sdust-app>).at(0,default:none)
        if p!=none and p.location().page()<=l.page(){
          let roots=query(heading.where(level:1)).filter(h=>h.numbering!=none and h.location().page()>=p.location().page() and h.location().page()<=l.page())
          numbering("A",if roots.len()==0{1}else{counter(heading).at(roots.last().location()).first()})
        }else{chapter(l)}
      }
      let c=this(ref.location())
      [#c.#(all.slice(0,calc.min(n,all.len())).filter(x=>this(x.location())==c).len())]
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>number(fs,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>number(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show table:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:h(2em))
  set figure(gap:6pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let translated(f,txt,lang)=context{
    if txt!=[]{
      [#metadata((loc:f.location(),text:txt))<sdust-caption-en>]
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
          block(width:100%,inset:(bottom:5pt),cen([表 #number(ts,counter(ts).at(f.location()).first()) #f.caption.body（续）],n:10.5pt,f:face,w:"regular"))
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
  let es=math.equation.where(block:true)
  set math.equation(numbering:n=>[(#number(es,n))],number-align:right)
  show footnote.entry:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  slots.body
  if slots.bibliography!=none{new();title([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:9.5pt)}
  if "appendix" in slots{
    new();[#metadata(none)<sdust-app>]
    {
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[附录 #numbering("A",n.pos().first()) ]}else{numbering("A.1",..n.pos())})
      let xs=kids(slots.appendix)
      let root(h)=h.func()==heading and h.at("depth",default:h.at("level",default:1))==1
      let k=xs.position(root)
      if k==none{title([附录 A]);xs.join()}
      else if k>0{
        let pre=xs.slice(0,k)

        ((xs.at(k),)+pre+xs.slice(k+1)).join()
      }else{xs.join()}
    }
  }
  if not meta.is_blind and "acknowledgements" in slots{new();title([致谢]);slots.acknowledgements}
}
