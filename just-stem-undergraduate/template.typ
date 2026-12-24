#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let p(k)=if meta.is_blind{""}else{g(k)}
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif.slice(0,-2)+zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let english=latin-serif
  let paper=(paper:"a4",margin:(left:35mm,right:20mm,top:25.4mm,bottom:25.4mm))
  let leaf(x)=page(paper:"a4",margin:(x:27mm,y:25.4mm),header:none,footer:none,numbering:none,x)
  let new()=pagebreak(weak:true)
  let cen(x,n:22pt,f:face,w:"bold",lead:4pt)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,justify:false)
    text(x,font:f,size:n,weight:w)
  }))
  let plain(x)=block({set par(first-line-indent:0pt);x})
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  show super:s=>{show "〔": [［];show "〕": [］];s}
  show link:l=>{show "〔": [［];show "〕": [］];l}
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
  let info=(([学生姓名：],names.join("、")),([专　　业：],g("major")),([学　　号：],p("student_id")),
    ([指导教师：],p("supervisor")),([学　　院：],p("college")))
  let fields(out)=align(center,block(width:110mm,grid(columns:(34mm,1fr),column-gutter:5pt,row-gutter:if out{5pt}else{8pt},
    align:left+horizon,..info.map(((k,x))=>(
      text(k,font:black,size:if out{16pt}else{14pt},weight:if out{"bold"}else{"regular"}),
      block(width:100%,inset:(bottom:3pt),stroke:if out{(bottom:.45pt)}else{none},
        if out{cen(x,n:16pt,f:face)}else{plain(text(x,font:face,size:14pt))}))).flatten())))
  leaf({
    if meta.is_blind{v(26.3mm)}else{align(center,image("just-school.png",width:128.5mm))}
    v(8mm);cen([本科毕业设计（论文）],n:33pt,f:black)
    v(7mm)
    if meta.is_blind{v(58.5mm)}else{align(center,image("just-emblem.png",width:58.5mm))}
    v(5mm);align(center,block(width:112mm,cen(meta.title,n:22pt,f:black)))
    v(1fr)
    fields(true)
    if p("date_zh")!=""{v(5mm);cen(p("date_zh"),n:18pt,f:black,w:"regular")}
    v(2mm)
  })
  leaf({
    v(35mm)
    if not meta.is_blind{cen([江苏科技大学],n:18pt,f:black,w:"regular")}else{v(18pt)}
    v(12pt);cen([本科毕业设计（论文）],n:24pt,f:black,w:"regular")
    v(25mm);cen(meta.title,n:20pt,f:black)
    if g("title_en")!=""{v(12pt);align(center,block(width:118mm,cen(g("title_en"),n:14pt,f:english,w:"regular")))}
    v(1fr);fields(false)
    if p("date")!=""{v(10mm);cen(p("date"),n:16pt,f:face,w:"regular")}
    v(6mm)
  })
  if p("task_pdf")!=""{oni-embed-pdf-pages(p("task_pdf"),pages:range(1,calc.floor(calc.max(1,g("task_pages",d:1)))+1))}
  let num(..x)={
    let a=x.pos();let lv=a.len()
    if lv==1{[第#numbering("一",a.first())章]}
    else if lv<=3{a.map(str).join(".")}
    else if lv==4{numbering("（1）",a.last())}
    else if lv==5{numbering("①",a.last())}
    else{a.map(str).join(".")}
  }
  let ready(x)=if x.func()==text{x.text}else if x.func()==[].func(){x.children.map(ready).join("")}else{""}
  let terminal(k)=k.level==1 and ready(k.body) in ("结论","结语","结束语")
  let pre(k)=if k.numbering==none or terminal(k){[]}else{[#numbering(k.numbering,..counter(heading).at(k.location()))#h(1em)]}
  let main(l)=query(<just-main>).any(x=>x.location().page()<=l.page())
  let folio(l)={
    let n=counter(page).at(l).first()
    if main(l){str(n)}else{numbering("I",n)}
  }
  let head()=context{
    if not meta.is_blind and (main(here()) or query(<just-toc>).any(x=>x.location().page()<=here().page())){
      cen([江苏科技大学本科毕业设计（论文）],n:10.5pt,w:"regular")
      v(3pt);line(length:100%,stroke:.4pt)
    }
  }
  let title(x,listed:true)=heading(x,numbering:none,outlined:listed)
  set heading(numbering:num)
  show heading:k=>{
    let lv=k.level
    let h=context text([#pre(k)#k.body],font:face,size:(22pt,15pt,15pt).at(lv - 1,default:12pt),
      weight:if lv<=3{"bold"}else{"regular"})
    block(width:100%,above:9pt,below:9pt,sticky:true,if lv==1{align(center,h)}else if lv>=4{pad(left:24pt,h)}else{h})
  }
  set page(..paper,header:head(),header-ascent:4mm,footer:context move(dx:-7.5mm,cen(folio(here()),n:10.5pt,f:english,w:"regular")),footer-descent:3mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    v(12mm);cen([摘　要]);v(17pt)
    {set text(size:14pt);set par(leading:7pt);slots.abstract
     if meta.keywords_list.len()>0{v(12pt);[ #strong[关键词]：#meta.keywords_list.join("；")]}}
    new()
  }
  if "abstract-en" in slots{
    v(12mm);cen([Abstract],f:english);v(17pt)
    {set text(font:english,lang:"en",size:14pt);set par(leading:7pt);slots.at("abstract-en")
     if meta.keywords_en_list.len()>0{v(12pt);[#strong[Keywords]: #meta.keywords_en_list.join("; ")]}}
    new()
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let full="abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading)
  if full{
    [#metadata(none)<just-toc>];title([目　录],listed:false);v(8pt)
    context for h in query(heading).filter(x=>x.outlined and x.level<=3){
      block(above:6pt,link(h.location(),pad(left:(h.level - 1)*24pt,
        text([#pre(h)#h.body #box(width:1fr,repeat[.]) (#folio(h.location()))],font:face,
          size:if h.level==1{15pt}else{12pt},weight:if h.level==1{"bold"}else{"regular"}))))
    }
    new()
  }
  counter(page).update(1);[#metadata(none)<just-main>]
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
        let p=query(<just-app>).at(0,default:none)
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
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:c=>{show regex("[A-Za-z]+"):set text(font:english,size:10.5pt);c}
  show table:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:h(2em))
  set figure(gap:6pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let translated(f,txt,lang)=context{
    if txt!=[]{
      [#metadata((loc:f.location(),text:txt))<just-caption-en>]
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
      show regex("[A-Za-z]+"):set text(font:english,size:10.5pt)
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
  let es=math.equation.where(block:true)
  set math.equation(numbering:n=>[（#number(es,n)）],number-align:right)
  show footnote.entry:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:e=>{show regex("[A-Za-z]+"):set text(font:english,size:9pt);e}
  set footnote(numbering:n=>context{
    let all=query(footnote)
    let current=all.at(n - 1,default:none)
    let i=if current==none{n}else{all.slice(0,calc.min(n,all.len())).filter(x=>x.location().page()==current.location().page()).len()}
    str(i)
  })
  {show regex("[A-Za-z]+"):m=>context if text.size==12pt{text(m,font:english,size:14pt)}else{m};slots.body}
  if not meta.is_blind and "acknowledgements" in slots{new();title([致谢]);slots.acknowledgements}
  if slots.bibliography!=none{
    new();title([参考文献])
    let b=slots.at("bib_entries",default:())
    let refs=(slots.at("bib_manual", default: none))+if b.len()==0{[]}else{oni-bib-default(entries:b.map(e=>{
      if e.label!=none{e.label=[［#e.label］]};e
    }))}
    render-bib(refs,size:10.5pt,leading:5.25pt)
  }
  if "appendix" in slots{
    new();[#metadata(none)<just-app>];title([附录])
    {show heading.where(depth:1):set heading(level:2,numbering:none)
     set heading(numbering:none);slots.appendix}
  }
}
