#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let p(k)=if meta.is_blind{""}else{g(k)}
  let authors=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif.slice(0,-2)+zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let english=latin-serif
  let sheet=(paper:"a4",margin:(left:30mm,right:25mm,top:30mm,bottom:25mm))
  let leaf(x,fill:none)=page(..sheet,header:none,footer:none,numbering:none,fill:fill,x)
  let new()=pagebreak(weak:true)
  let cen(x,n:16pt,f:face,w:"bold",lead:4pt)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,justify:false)
    text(x,font:f,size:n,weight:w)
  }))
  let plain(x)=block({set par(first-line-indent:0pt);x})
  let name=if meta.is_blind{[学校]}else{[常州大学]}
  let sig(n)=line(length:n,stroke:.35pt)
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  let prof=g("prof")==true
  let fulltime=if g("part_time")==true{[（非全日制专业学位）]}else{[（全日制专业学位）]}
  let deg=if prof and not meta.is_blind{[硕士专业学位论文]}else{[硕士学位论文]}
  leaf({
    set par(first-line-indent:0pt)
    let id=if meta.is_blind{g("blind_id")}else{p("student_id")}
    align(right,[学号：#id])
    v(19mm);cen([常州大学],n:37pt,f:black)
    v(8mm);cen(deg,n:28pt,f:black)
    if prof{v(8pt);cen(fulltime,n:16pt)}
    v(10mm);cen(meta.title,n:22pt,f:black)
    v(1fr)
    let rows=((if meta.is_blind{()}else{(([研 究 生 姓 名],authors.join("、")),([指 导 教 师 姓 名],p("supervisor")))})
      +(if prof and not meta.is_blind{(([企 业 导 师 姓 名],p("external")),)}else{()})
      +(([申 请 学 位 类 别],g("degree")),(if prof{[专 业 领 域 名 称]}else{[学 科、专 业 名 称]},g("major")),([研　究　方　向],g("research")))
      +(if meta.is_blind{(([论 文 提 交 日 期],g("date")),)}else{()}))
    align(center,block(width:117mm,grid(columns:(52mm,1fr),row-gutter:7pt,align:left+horizon,
      ..rows.map(((k,x))=>(text(k,size:14pt,weight:"bold"),
        block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),cen(x,n:14pt,w:"regular")))).flatten())))
    if not meta.is_blind and p("date")!=""{v(10mm);cen(p("date"),n:14pt)}
    v(9mm)
  },fill:if not meta.is_blind and g("print_cover")==true{rgb("#e1edd9")}else{none})
  if not meta.is_blind{leaf({
    v(19mm);cen((if g("title_en") not in (none,""){g("title_en")}else{meta.title}),n:18pt,f:english)
    v(23mm);cen([A Dissertation Submitted to],n:18pt,f:english);v(5mm);cen([Changzhou University],n:18pt,f:english)
    v(9mm);cen([By],n:16pt,f:english)
    v(9mm);cen(p("author_en"),n:16pt,f:english);if g("major_en")!=""{v(6pt);cen([(#g("major_en"))],n:14pt,f:english)}
    if p("supervisor_en")!=""{v(10mm);cen([Dissertation Supervisor: #p("supervisor_en")],n:16pt,f:english)}
    v(1fr);cen(p("date_en"),n:16pt,f:english);v(11mm)
  })}
  if p("signed_pdf")!=""{oni-embed-pdf-pages(p("signed_pdf"),pages:(1,))}
  else{leaf({
    v(15mm);cen([常州大学学位论文原创性声明]);v(18pt)
    [本人郑重声明：所呈交的学位论文是本人在导师指导下独立进行的研究工作及取得的研究成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在论文中以明确方式标明。本人已完全意识到本声明的法律结果由本人承担。]
    v(15pt);plain([作者签名：#sig(22mm)　签字日期：　　年　　月　　日])
    v(25mm);cen([学位论文版权使用授权的说明]);v(18pt)
    [本学位论文作者完全了解常州大学有关保留、使用学位论文的规定，即：研究生在校攻读学位期间论文工作的知识产权单位属常州大学。学校有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许论文被查阅和借阅。学校可以公布学位论文的全部或部分内容，可以采用影印、缩印或扫描等复制手段保存、汇编本学位论文。]
    if g("embargo")!=""{[本学位论文属于保密范围，在#g("embargo")年解密后适用本授权书。]}
    else{[本学位论文不属于保密范围，适用本授权书。]}
    v(15pt);plain([学位论文作者签名：#sig(20mm)　签字日期：　　年　　月　　日]);v(9pt)
    plain([导师签名：#sig(38mm)　签字日期：　　年　　月　　日])
  })}
  let num(..x)=x.pos().map(str).join(".")
  let main(l)=query(<cczu-main>).any(q=>q.location().page()<=l.page())
  let folio(l)=if main(l){str(counter(page).at(l).first())}else{numbering("I",counter(page).at(l).first())}
  let pre(k)=if k.numbering==none{[]}else{[#numbering(k.numbering,..counter(heading).at(k.location()))#h(.7em)]}
  let foot()=context{
    if main(here()){cen(folio(here()),n:10.5pt,f:english,w:"regular")}
  }
  let head()=context{
    if main(here()){
      let page=here().page()
      let prev=query(heading.where(level:1)).filter(h=>h.location().page()<=page).at(-1,default:none)
      if prev!=none{cen([#pre(prev)#prev.body],n:10.5pt,w:"regular")}
    }
  }
  let title(x,listed:true)=heading(x,numbering:none,outlined:listed)
  set heading(numbering:num)
  show heading:k=>{
    let lv=k.level
    let h=context text([#pre(k)#k.body],font:if lv>=4{zh-kai}else{black},
      size:(15pt,14pt,12pt).at(lv - 1,default:12pt),weight:if lv>=4{"regular"}else{"bold"})
    block(width:100%,above:20pt,below:20pt,sticky:true,if lv==1 and k.numbering==none{align(center,h)}else{h})
  }
  set page(..sheet,header:head(),header-ascent:4mm,footer:foot(),footer-descent:4mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    [#metadata([中文摘要])<cczu-front>];v(14mm);cen([中 文 摘 要],f:black);v(18pt)
    {set text(size:14pt);set par(leading:6pt);slots.abstract
      if meta.keywords_list.len()>0{v(22pt);plain([#text(weight:"bold",font:black)[关键词]：#meta.keywords_list.join("；")])}}
    new()
  }
  if "abstract-en" in slots{
    [#metadata([ABSTRACT])<cczu-front>];v(14mm);cen([ABSTRACT],f:english);v(18pt)
    {set text(font:english,lang:"en",size:14pt);set par(leading:6pt);slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{v(22pt);plain([#strong[KEY WORDS]: #meta.keywords_en_list.join("; ")])}}
    new()
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let full="abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading)
  if full{
    v(4mm);cen([目　录]);v(18pt)
    context{
      let row=(k,lab,level)=>block(above:6pt,link(k,pad(left:level*18pt,
        text([#lab #box(width:1fr,repeat[.]) #folio(k)],font:face,size:12pt))))
      let apps=query(<cczu-app>)
      let special=([攻读学位期间研究成果],[致谢])
      let heads=query(heading).filter(h=>h.outlined and h.level<=3)
      let first=apps.at(0,default:none)
      for h in heads.filter(x=>not special.contains(x.body) and (first==none or x.location().page() < first.location().page())){row(h.location(),[#pre(h)#h.body],h.level - 1)}
      for a in apps{row(a.location(),[附录#a.value],0)}
      for h in heads.filter(x=>special.contains(x.body)){row(h.location(),h.body,0)}
    }
    new()
  }
  if "symbols" in slots{
    [#metadata([术语表])<cczu-front>];cen([术 语 表]);v(18pt);slots.symbols;new()
  }
  counter(page).update(1);[#metadata(none)<cczu-main>]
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
        let p=query(<cczu-app>).at(0,default:none)
        if p!=none and p.location().page()<=l.page(){"A"}else{chapter(l)}
      }
      let c=this(ref.location())
      [#(c)－#(all.slice(0,calc.min(n,all.len())).filter(x=>this(x.location())==c).len())]
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>number(fs,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>number(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-kai,size:10.5pt,weight:"regular")
  show table:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:h(2em))
  set figure(gap:6pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let translated(f,txt,lang)=context{
    if txt!=[]{
      [#metadata((loc:f.location(),text:txt))<cczu-caption-en>]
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
      x
    }
    block(above:20pt,below:20pt,f)
  }
  let chart(f)={
    show table:t=>{
      let row=t.children.at(0,default:none)
      if row!=none and row.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let r=table.cell(colspan:row.children.len(),inset:0pt,context if here().page() > f.location().page() and f.caption!=none{block(width:100%,inset:(bottom:5pt),{
          cen([表 #number(ts,counter(ts).at(f.location()).first()) #f.caption.body（续）],n:10.5pt,f:face,w:"regular")
        })})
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
  show footnote.entry:set text(font:face,size:10.5pt)
  set footnote(numbering:"[1]")
  slots.body
  if slots.bibliography!=none{new();title([参考文献]);v(8pt)
    render-bib(slots.bibliography,size:10.5pt,leading:9.5pt)}
  if "appendix" in slots{
    new()
    let a=slots.appendix;let groups=kids(a).filter(x=>x.func()==heading and x.depth==1)
    if groups.len()==0{[#metadata("A")<cczu-app>];title([附录A]);a}
    else{
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[附录#numbering("A",n.pos().first())]}else{n.pos().map(str).join(".")})
      show heading.where(level:1):k=>{
        new()
        context{
          let a=numbering("A",counter(heading).at(k.location()).first())
          [#metadata(a)<cczu-app>]
          cen(pre(k));cen(k.body,n:14pt)
        }
      }
      a
    }
  }
  if not meta.is_blind and "publications" in slots{new();title([攻读学位期间研究成果]);slots.publications}
  if not meta.is_blind and "acknowledgements" in slots{new();title([致谢]);slots.acknowledgements}
  [#metadata(none)<cczu-end>]
}
