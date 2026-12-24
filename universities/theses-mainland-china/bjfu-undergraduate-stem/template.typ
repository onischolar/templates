#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:(left:30mm,top:30mm,right:25mm,bottom:25mm));let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"");let sw(k)=meta.at(k,default:false)
  let blind=meta.is_blind;let design=sw("design")
  let eng=false
  let header-label=if design{"北京林业大学本科毕业设计"}else{"北京林业大学本科毕业论文"}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)};let split-caption(c)={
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
  let root(x)=x.func()==heading and x.depth==1
  let new()=pagebreak(weak:true);let cen(c,n:16pt,f:zh-sans,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text([#c],font:f,size:n,weight:w)
  })
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:0pt,justify:true)
  let opt=g("discipline")
  let col=if opt=="文"{rgb("#f5d6c6")}else if opt=="工"{rgb("#f4e1ab")}else if opt=="农"{rgb("#e4edbc")}else{rgb("#d4d5d6")}
  let art=if opt=="文"{"arts.jpg"}else if opt=="工"{"engineering.jpg"}else if opt=="农"{"agriculture.jpg"}else{"science.jpg"}
  let leaf(c,fill:none,bg:none)=page(..sheet,fill:fill,background:bg,header:none,footer:none,numbering:none,c)
  let secret(k)=if blind{""}else{g(k)}
  let form(label,value)=(text(label,size:14pt),block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),cen(value,n:14pt,f:face)))
  leaf({
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    align(right,text([学校代码：10022],size:10.5pt))
    v(7mm)
    if not blind{
      align(center,grid(columns:(27mm,76mm),column-gutter:3mm,align:center+horizon,image("crest.png",width:27mm),
        {image("wordmark.png",width:76mm);cen([Beijing Forestry University],n:11pt,f:latin-serif)}))
    }else{v(27mm)}
    v(11mm);cen([本科毕业论文（设计）],n:22pt,f:face,w:"bold")
    v(1fr);cen(meta.title,n:16pt,f:face,w:"bold");cen([（中文题名）],n:10.5pt,f:face)
    v(9pt);cen(g("title_en"),n:14pt,f:latin-serif,w:"bold")
    align(center,line(length:85%,stroke:.4pt));cen([（英文题名）],n:10.5pt,f:face)
    v(11pt);cen(names.join("、"),n:14pt,f:face);cen([（作者姓名）],n:10.5pt,f:face)
    v(1fr)
    align(center,grid(columns:(30mm,65mm),row-gutter:6pt,align:left+horizon,
      ..form("学　　院",secret("college")),..form("专　　业",g("major")),..form("指导教师",secret("advisor")),
      ..(if secret("coadvisor")!=""{form("",secret("coadvisor"))}else{()})))
    v(1fr);cen(g("date"),n:14pt,f:face)
  },fill:col)
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(18mm);cen([独创性声明],n:16pt,f:face,w:"bold");v(12pt)
      [本人声明所呈交的论文（设计）是本人在导师指导下独立进行的设计、研究工作及取得的设计、研究成果。尽我所知，除了论文（设计）中特别加以标注和致谢的地方外，论文（设计）中不包含其他人已经发表或撰写过的研究成果，本论文（设计）中没有抄袭他人研究成果和伪造数据等行为。与我共同工作的人员对本研究所做的任何贡献均已在论文（设计）中作了明确的说明并表示了谢意。]
      v(12mm);align(center,[作者签名：　　　　　　　　日期：　　年　月　日])
      v(14mm);cen([关于毕业论文（设计）使用授权的说明],n:16pt,f:face,w:"bold");v(12pt)
      [本人完全了解北京林业大学有关保留、使用毕业论文（设计）的规定，即：本科生在校期间毕业论文（设计）工作的知识产权单位属北京林业大学；学校有权保留并向国家有关部门或机构送交论文（设计）的纸质版和电子版，允许毕业论文（设计）被查阅、借阅和复印；学校可以将毕业论文（设计）的全部或部分内容公开或编入有关数据库进行检索，可以允许采用影印、缩印或其它复制手段保存、汇编毕业论文（设计）。]
      parbreak();[（保密的论文在解密后应适用本授权书）]
      v(12mm);align(center,[作者签名：　　　　　　指导老师签名：]);parbreak()
      align(center,[日　期：　　年　月　日])
    })}
  }
  let roman(loc)=not query(<bjfu-body>).any(x=>x.location().page()<=loc.page())
  let folio(loc)=numbering(if roman(loc){"I"}else{"1"},..counter(page).at(loc))
  let hdr=cen(header-label,n:9pt,f:face)
  let foot=context cen(folio(here()),n:10.5pt,f:latin-serif)
  let chapter(..xs)=numbering("1.1",..xs.pos())
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level
    set text(font:face,size:(16pt,14pt,12pt).at(l - 1,default:12pt),weight:if l<=3{"bold"}else{"regular"})
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},block(sticky:true,above:if l < 3{.5em}else{0pt},below:if l==1{.5em}else{0pt},it))
  }
  let section(t,c,track:true)={new();heading(t,outlined:track,numbering:none);c}
  let keys(t,x,sep:", ")=if x.len()>0{v(7pt);block({set par(first-line-indent:0pt);[ #t #x.join(sep) ]})}
  let ap-title(letter,c)=[附录#letter#h(1em)#c]
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  let chapters=nodes(slots.body)
  set page(..sheet,header:hdr,header-ascent:12.2mm,footer:foot,footer-descent:5.15mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    set par(leading:6pt)
    cen([摘要],n:16pt,f:face,w:"bold");v(6pt)
    text(slots.abstract,font:zh-kai);v(5pt);keys(strong[关键词：],meta.keywords_list,sep:"，")
  }
  if "abstract-en" in slots{
    new()
    set text(font:latin-serif,lang:"en",size:12pt)
    set par(leading:3pt)
    cen([Abstract],n:16pt,f:latin-serif,w:"bold");v(6pt)
    slots.at("abstract-en");v(5pt);keys(strong[Keywords: ],meta.keywords_en_list)

  }
  if chapters.any(root){
    new();cen([目　录],n:16pt,f:face);v(8pt)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),weight:if it.level==1{"bold"}else{"regular"}) #box(width:1fr,it.fill) #context folio(it.element.location())
    ]))
    set text(size:10.5pt);set par(first-line-indent:0pt,leading:2.6pt,spacing:0pt)
    outline(title:none,depth:3,indent:1em)
    
  }
  if "symbols" in slots{section([主要符号对照表],slots.symbols,track:false)}
  new()
  set page(..sheet,header:hdr,header-ascent:12.2mm,footer:foot,footer-descent:5.15mm,numbering:none)
  counter(page).update(1)
  [#metadata(none)<bjfu-body>]
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:if eng{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if eng{[Tab.]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(inset:(bottom:5pt),cen([#(if eng{[Tab.]}else{[续表]}) #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))#(if eng{[ (continued)]})],n:10.5pt,f:face))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.5pt),..h.children.map(x=>strong(x)),
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  show quote.where(block:true):set text(font:zh-kai)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:6.09pt))
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,justify:true)
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(xs,appendix:false)={
    let j=0
    if appendix and not xs.any(root){new();reset();j=1;heading(ap-title("A",[]),numbering:none)}
    for x in xs{
      if root(x){
        new();reset();j+=1
        if appendix{
          let h=heading(ap-title(numbering("A",j),x.body),numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((j,0))
        }else{x}
      }else{
        let k=calc.max(1,j)
        let pat=if appendix{"A.1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:i=>numbering(pat,k,i))
        set math.equation(numbering:i=>[(#numbering(if appendix{"A1"}else{"1.1"},k,i))])
        x
      }
    }
  }
  series(chapters)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],{
      let entries=slots.bib_entries
      render-bib(slots.at("bib_manual",default:none),size:10.5pt,
        leading:2.6pt,entry-spacing:0pt)
      if entries.len()>0 {
        render-bib(oni-bib-default(mode:"hanging",entries:entries),size:10.5pt,
          leading:2.6pt,entry-spacing:0pt,hanging-indent:2em)
      }
    })
  }
  if not blind and "acknowledgements" in slots{section([致谢],text(slots.acknowledgements,size:10.5pt))}
  if "appendix" in slots{
    set text(size:10.5pt)
    let xs=nodes(slots.appendix)
    let first=xs.position(root)
    if first==none{series(xs,appendix:true)}
    else{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      series((xs.at(first),)+intro+xs.slice(first+1),appendix:true)
    }
  }
  if not blind{leaf([],bg:image(art,width:100%,height:100%,fit:"stretch"))}
}
