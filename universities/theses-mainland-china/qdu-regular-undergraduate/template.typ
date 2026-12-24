// School emblem lockup artwork from QDU/qdubachelor-tex.
// MIT License
// 
// Copyright (c) 2022 Charles Dong
// 
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
// 
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
// 
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let p(k)=if meta.is_blind{""}else{g(k)}
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let design=g("design")==true
  let face=latin-serif.slice(0,-2)+zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let paper=(paper:"a4",margin:(left:25mm,right:20mm,top:20mm,bottom:20mm))
  let leaf(x)=page(..paper,header:none,footer:none,numbering:none,{set par(spacing:0pt);x})
  let new()=pagebreak(weak:true)
  let cen(x,n:16pt,f:black,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    text(x,font:f,size:n,weight:w)
  }))
  let plain(x)=block({set par(first-line-indent:0pt);x})
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  leaf({
    v(15mm)
    if meta.is_blind{v(38.5mm)}else{align(center,image("qdu-logo.png",width:110mm))}
    v(25mm)
    cen([本科毕业论文(设计)],n:36pt,f:zh-serif)
    v(1fr)
    let rules=(( [题　　目：],meta.title),([学　　院：],p("school")),([专　　业：],g("major")),
      ([姓　　名：],names.join("、")),([指导教师：],p("supervisor")))
    align(center,block(width:112mm,grid(columns:(29mm,1fr),column-gutter:3mm,row-gutter:7pt,align:left+horizon,
      ..rules.map(((a,b))=>(text(a,font:zh-fangsong,size:15pt,weight:"bold"),
        block(width:100%,inset:(bottom:4pt),stroke:(bottom:1pt),cen(b,n:15pt)))).flatten())))
    if p("date")!=""{v(12pt);cen(p("date"),n:14pt,f:zh-fangsong)}
    v(13mm)
  })
  leaf({
    v(1fr);cen(meta.title,n:22pt)
    if g("title_en")!=""{v(10pt);cen(g("title_en"),n:22pt,f:latin-serif)}
    v(1fr)
  })
  if p("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
  else{leaf({
    v(10mm);cen([郑 重 声 明]);v(18pt)
    [本人呈交的学位论文（设计），是在指导教师的指导下，独立进行研究工作所取得的成果，所有数据、图片资料真实可靠。除文中已经注明引用的内容外，本学位论文（设计）的研究成果不包含他人享有著作权的内容。对本论文（设计）所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确的方式标明。本学位论文（设计）的知识产权归属于青岛大学。]
    v(14pt)
    cen([本人签名：#line(length:33mm,stroke:.35pt) #h(15mm) 日期：#line(length:33mm,stroke:.35pt)],n:12pt,f:face,w:"regular")
  })}
  let num(..x)={
    let a=x.pos();let lv=a.len()
    if lv==1{[第#numbering("一",a.first())章]}
    else if lv<=4{a.map(str).join(".")}
    else if lv==5{numbering("（1）",a.last())}
    else if lv==6{numbering("①",a.last())}
    else{a.map(str).join(".")}
  }
  let front(l)=query(<qdu-contents>).any(x=>x.location().page()<=l.page())
  let main(l)=query(<qdu-main>).any(x=>x.location().page()<=l.page())
  let pg(l)={
    let n=counter(page).at(l).first()
    if main(l){str(n)}else if front(l){numbering("I",n)}else{[]}
  }
  let head()=context{
    if main(here()) and not meta.is_blind{
      cen([青岛大学本科毕业论文（设计）],n:10.5pt,f:face,w:"regular")
      v(3pt);line(length:100%,stroke:.4pt)
    }
  }
  let pre(k)=if k.numbering==none{[]}else{[#numbering(k.numbering,..counter(heading).at(k.location()))#h(1em)]}
  let title(x,listed:true)=heading(x,numbering:none,outlined:listed)
  set heading(numbering:num)
  show heading:k=>{
    let lv=k.level
    let h=context text([#pre(k)#k.body],font:if lv<=3{black}else{face},size:(16pt,15pt,14pt).at(lv - 1,default:12pt),weight:if lv<=3{"bold"}else{"regular"})
    block(width:100%,above:if lv<=2{14pt}else{8pt},below:if lv==1{13pt}else{6pt},
      sticky:true,if lv==1{align(center,h)}else{h})
  }
  set page(..paper,header:head(),header-ascent:1mm,
    footer:context cen(pg(here()),n:10.5pt,f:latin-serif,w:"regular"),footer-descent:4.5mm,numbering:none)
  if "abstract" in slots{
    v(10mm);cen(if design{[设 计 总 说 明]}else{[摘　要]});v(12mm)
    slots.abstract
    if meta.keywords_list.len()>0{v(12pt);plain([#strong[关键词]#h(1em)#meta.keywords_list.join("　")])}
    new()
  }
  if "abstract-en" in slots{
    v(10mm);cen(if design{[Design Overview]}else{[Abstract]},f:latin-serif);v(12mm)
    set text(font:latin-serif,lang:"en",size:14pt)
    {set par(first-line-indent:(amount:2em,all:true));slots.at("abstract-en")}
    if meta.keywords_en_list.len()>0{v(14pt);plain([#strong[Keywords]#h(1em)#meta.keywords_en_list.join("　")])}
    new()
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let full="abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading)
  if full{
    counter(page).update(1);[#metadata(none)<qdu-contents>];title([目　录],listed:false)
    context for h in query(heading).filter(x=>x.outlined and x.level<=3){
      block(above:6pt,link(h.location(),pad(left:(h.level - 1)*20pt,
        text([#pre(h)#h.body #box(width:1fr,repeat[.]) #pg(h.location())],font:face,size:12pt))))
    }
    new()
  }
  counter(page).update(1);[#metadata(none)<qdu-main>]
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
        let p=query(<qdu-app>).at(0,default:none)
        if p!=none and p.location().page()<=l.page(){"A"}else{chapter(l)}
      }
      let c=this(ref.location())
      [#(c)-#(all.slice(0,calc.min(n,all.len())).filter(x=>this(x.location())==c).len())]
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>number(fs,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>number(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show table:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:h(2em))
  set figure(gap:6pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let translated(f,txt,lang)=context{
    if txt!=[]{
      [#metadata((loc:f.location(),text:txt))<qdu-caption-en>]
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
  if not meta.is_blind and "acknowledgements" in slots{new();title([谢　辞]);slots.acknowledgements}
  if slots.bibliography!=none{new();title([参考文献]);render-bib(slots.bibliography,size:12pt,leading:7pt)}
  if "appendix" in slots{
    new();[#metadata(none)<qdu-app>];title([附　录])
    {show heading.where(depth:1):set heading(level:2,numbering:none)
     set heading(numbering:none);slots.appendix}
  }
}
