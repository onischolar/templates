/* Cover image and declaration evidence: jiangcai-jufe-master-thesis 0.1.1.
MIT License

Copyright (c) 2025 章迎潭

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif
  let hei=zh-sans
  let params=(paper:"a4",margin:(top:35mm,bottom:25mm,left:25mm,right:25mm))
  let leaf(c)=page(..params,header:none,footer:none,numbering:none,c)
  let br()=pagebreak(weak:true)
  let cen(c,n:16pt,font:hei,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text(c,font:font,size:n,weight:w)
  })
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let circle="①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()
  let circ(k)=if k<=circle.len(){circle.at(k - 1)}else{[(#k)]}
  let number(..xs)={
    let v=xs.pos();let n=v.len();let k=v.last()
    if n<=3{[#numbering("1.1",..v)#h(1em)]}else if n==4{[(#k)#h(.5em)]}else{circ(k)+h(.5em)}
  }
  show: oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7.5pt,spacing:0pt)
  let boxline(c,font:face,n:14pt)=block(width:100%,stroke:(bottom:.5pt),inset:(x:2pt,bottom:3pt),cen(c,n:n,font:font,w:"regular"))
  let info=(
    ..(if blind{()}else{(([作　　者],names.join("、")),([导　　师],p("mentor")))}),
    ([申请学位],g("degree")),([学院名称],p("academy")),([学科专业],g("subject")),([研究方向],p("research")),
  )
  if g("without_cover")!=true{
    if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
    else{leaf({
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
      align(top,grid(columns:(1fr,132pt),column-gutter:10pt,align:top,[
        #if not blind{image("wordmark.png",width:232pt)}
      ],text(size:10.5pt,font:hei,grid(columns:(62pt,1fr),row-gutter:6pt,align:horizon,
        ..(([学校代码],p("school_code")),([密级],g("security")),([中图分类号],g("clc")),([UDC],g("udc"))).map(((k,v))=>(k,boxline(v,n:10.5pt))).flatten()))))
      v(1fr)
      cen(text(tracking:7pt,[硕士学位论文]),n:45pt,font:face)
      v(10pt);cen([MASTER DISSERTATION],n:26pt,font:face)
      v(1fr)
      grid(columns:(73pt,1fr),row-gutter:10pt,align:center+horizon,
        text([论文题目#linebreak()（中文）],font:hei,size:14pt),boxline(meta.title,font:zh-kai,n:16pt),
        text([论文题目#linebreak()（英文）],font:hei,size:14pt),boxline(g("title_en"),font:latin-serif,n:14pt))
      v(24pt)
      grid(columns:(64pt,1fr,64pt,1fr),row-gutter:10pt,align:center+horizon,
        ..info.map(((k,v))=>(text(k,font:hei,size:14pt),boxline(v,font:zh-kai,n:14pt))).flatten())
      v(26pt);cen(g("date"),n:18pt,font:zh-kai,w:"regular")
    })}
  }
  if not blind{
    if g("title_page_pdf")!=""{oni-embed-pdf-pages(g("title_page_pdf"),pages:(1,))}
    else{leaf({
      v(28mm);cen([硕士学位论文],n:24pt,font:face)
      v(1fr);cen(meta.title,n:22pt,font:face)
      v(16pt);cen(g("title_en"),n:18pt,font:latin-serif);v(1fr)
      align(center,block(width:84%,grid(columns:(6em,1fr),row-gutter:9pt,align:left+horizon,
        ..info.map(((k,v))=>(text(k,font:hei,size:14pt),boxline(v,font:zh-kai,n:14pt))).flatten())))
      v(21pt);cen(g("date"),n:16pt,font:zh-kai,w:"regular")
    })}
    if g("signed_pdf")!=""{oni-embed-pdf-pages(g("signed_pdf"),pages:(1,))}
    else{leaf({
      set text(size:15pt)
      set par(leading:16pt)
      v(18pt);cen([独创性声明],n:22pt);v(21pt)
      [本人声明所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写的研究成果，也不包含为获得江西财经大学或其他教育机构的学位或证书所使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      v(40pt);align(right,text(size:14pt,[签名：　　　　　　　日期：　　　　　]))
      v(32pt);cen([关于论文使用授权的说明],n:22pt);v(21pt)
      [本人完全了解江西财经大学有关保留、使用学位论文的规定，即：学校有权保留送交论文的复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容，可以采用影印、缩印或其他复制手段保存论文。]
      parbreak();[（保密的论文在解密后遵守此规定）]
      v(45pt);align(right,text(size:14pt,[签名：　　　　导师签名：　　　　日期：　　　　]))
    })}
  }
  let seq=nodes(slots.body)
  let headings=seq.filter(h=>h.func()==heading and h.depth<=5)
  let en-text=g("toc_en").split("|")
  let tick(t,e,z:none)=[#metadata((t,e,z))<jufe-heading>]
  let label-title(t,e,listed:true,cent:true,zh-label:none)={
    tick(t,e,z:zh-label)
    {
      show heading:it=>block(width:100%,above:0pt,below:27pt,sticky:true,
        align(if cent{center}else{left},text(it.body,size:16pt,font:hei,weight:"bold")))
      heading(t,numbering:none,outlined:listed)
    }
  }
  let folio(fmt)=context cen(counter(page).display(fmt),n:9pt,font:latin-serif,w:"regular")
  let outline-name(el,en)=context {
    let loc=el.location()
    let ms=query(<jufe-heading>).filter(x=>{
      let at=x.location()
      at.page() < loc.page() or at.page()==loc.page() and at.position().y <= loc.position().y
    })
    let same=ms.filter(x=>x.value.first()==el.body)
    if same.len()>0{
      let (_,english,chinese)=same.last().value
      if en{english}else if chinese!=none{chinese}else{el.body}
    }else{el.body}
  }
  let display(loc)=context{
    let in-body=query(<jufe-body>).at(0,default:none)
    numbering(if in-body!=none and loc.page()>=in-body.location().page(){"1"}else{"I"},..counter(page).at(loc))
  }
  let contents(en:false)={
    br();cen(if en{[Contents]}else{[目　　录]});v(27pt)
    set text(font:if en{latin-serif+face}else{face},size:12pt)
    set par(first-line-indent:0pt,justify:false,leading:7.5pt,spacing:5pt)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #outline-name(it.element,en)
      #box(width:1fr,it.fill)#display(it.element.location())
    ]))
    outline(title:none,depth:5,indent:1em)
  }
  let mainhdr=context{
    let h=query(<jufe-header>).filter(x=>x.location().page()<=here().page())
    let t=if calc.odd(counter(page).get().first()) or h.len()==0{meta.title}else{h.last().value}
    stack(dir:ttb,spacing:3pt,cen(t,n:10.5pt,font:face,w:"regular"),line(length:100%,stroke:.75pt))
  }
  let keywords(tag,ks,sep,cn:false)=if ks.len()>0{
    v(19.5pt)
    block({text(tag,weight:"bold",font:if cn{hei}else{latin-serif});text(ks.join(sep),font:if cn{zh-fangsong}else{latin-serif})})
  }
  if headings.len()>0 or "abstract" in slots or "abstract-en" in slots{
    set page(..params,header:none,footer:folio("I"),footer-descent:12pt,numbering:none)
    counter(page).update(1)
    contents();contents(en:true)
    if "abstract" in slots{
      br();label-title([摘　　要],[Chinese Abstract],zh-label:[中文摘要]);slots.abstract;keywords([关键词：],meta.keywords_list,"；",cn:true)
    }
    if "abstract-en" in slots{
      br();label-title([Abstract],[English Abstract],zh-label:[英文摘要])
      {set text(font:latin-serif,lang:"en");slots.at("abstract-en");keywords([Key Words: ],meta.keywords_en_list,"; ")}
    }
    if g("lists")==true{context{
      if query(figure.where(kind:image))!=(){br();label-title([图目录],[List of Figures]);outline(target:figure.where(kind:image),title:none)}
      if query(figure.where(kind:table))!=(){br();label-title([表目录],[List of Tables]);outline(target:figure.where(kind:table),title:none)}
    }}
    if "symbols" in slots{br();label-title([主要符号表],[List of Symbols]);slots.symbols}
    if "abbreviations" in slots{br();label-title([缩略语表],[List of Abbreviations]);slots.abbreviations}
    br()
  }
  set page(..params,header:mainhdr,header-ascent:8pt,footer:folio("1"),footer-descent:12pt,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7.5pt,spacing:7.5pt)
  [#metadata(none)<jufe-body>]
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering:number)
  show heading:it=>{
    let k=it.level
    set text(font:if k<=3{hei}else{face},size:(16pt,14pt,12pt).at(k - 1,default:12pt))
    set par(first-line-indent:0pt,justify:false,leading:7.5pt)
    align(left,block(inset:(left:if k>3{2em}else{0pt}),above:if k==1{6pt}else{12pt},below:if k==1{27pt}else{9pt},sticky:true,it))
  }
  set figure(gap:10.5pt)
  show figure:set align(left)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  set figure.caption(separator:h(.55em))
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt)
  show figure.caption:it=>block(sticky:it.kind==table,width:100%,align(center,it))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        let more=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          align(right,text(size:10.5pt,[续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))]))
        })})
        table(columns:(1fr,)*n,table.header(more,table.hline(stroke:1.25pt),..h.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.25pt))
      }else{it}
    }
    block(above:12pt,below:12pt,breakable:true,f)
  }
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation.where(block:true):set block(above:12pt,below:12pt)
  set footnote(numbering:i=>context{
    let nt=query(footnote);let f=nt.at(i - 1,default:none)
    let n=if f==none{1}else{nt.slice(0,i).filter(q=>q.location().page()==f.location().page()).len()}
    circ(n)
  })
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  show super:set text(font:latin-serif)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let part(t,e,c,new:true)={
    if new{br()}
    [#metadata(t)<jufe-header>]
    label-title(t,e)
    c
  }
  if "preface" in slots{part([前言],[Preface],slots.preface,new:false)}
  let layout(x,app:false)={
    let ch=0
    let pos=if app{headings.len()}else{0}
    for a in x{
      if root(a){
        if ch>0 or not app and "preface" in slots{br()}
        ch+=1;reset()
        [#metadata(a.body)<jufe-header>]
      }
      if a.func()==heading and a.depth<=5 and (not app or root(a)){
        let en=en-text.at(pos,default:"")
        tick(a.body,if en==""{a.body}else{text(en)})
        pos+=1
      }
      if app and root(a){
        let h=heading(a.body,level:2,numbering:none)
        let l=a.at("label",default:none);if l==none{h}else{[#h#l]}
      }
      else{
        let j=calc.max(1,ch)
        let fmt=if app{"A.1"}else{"1.1"}
        set figure(numbering:k=>numbering(fmt,j,k))
        set math.equation(numbering:k=>[(#numbering(fmt,j,k))])
        a
      }
    }
  }
  layout(seq)
  if slots.bibliography!=none and slots.bibliography!=[]{
    part([参考文献],[References],{
      show regex("^([0-9]+)\\."): m=>[\[#m.text.slice(0,-1)\]]
      show regex("[A-Za-z][A-Za-z. '’-]*, 等\\."): m=>text(m.text.replace("等.", "et al."))
      render-bib(slots.bibliography,size:12pt,leading:7.5pt,entry-spacing:0pt)
    })
  }
  if "appendix" in slots{part([附录],[Appendix],layout(nodes(slots.appendix),app:true))}
  if not blind and "acknowledgements" in slots{part([致谢],[Acknowledgments],slots.acknowledgements)}
}
