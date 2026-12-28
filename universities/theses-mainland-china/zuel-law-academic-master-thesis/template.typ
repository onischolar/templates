
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:25mm))
  let cover-sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:25mm))
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)={
    let a=xs.pos();let n=numbering("一",a.last())
    if a.len()==1{[第#(n)章　　]}
    else if a.len()==2{[第#(n)节　　]}
    else if a.len()==3{[#n、]}
    else if a.len()==4{[（#n）]}
    else{numbering("1.",a.last())}
  }
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..cover-sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let folio(fmt)=context cen(counter(page).display(fmt),n:9pt)
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  if g("spine_only")==true and not anonymous{
    leaf({
      let row(s)=stack(dir:ttb,spacing:0pt,..s.clusters().map(c=>text(font:zh-kai,size:15pt,c)))
      align(center,row(meta.title));v(1fr);align(center,row("中南财经政法大学"))
    })
    return
  }
  leaf({
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    let tag(k,x)=text(size:14pt)[#k　#box(width:24mm,stroke:(bottom:.5pt),x)]
    grid(columns:(1.45fr,1fr),row-gutter:12pt,tag("分类号",g("clc")),tag("密级",g("confidentiality")),
      tag("U D C",g("udc")),tag("编号",[]))
    v(20mm)
    align(center,image("zuel-wordmark.png",width:137mm,alt:"中南财经政法大学"))
    v(7pt);cen([硕 士 学 位 论 文],n:22pt)
    v(25mm);cen(meta.title,n:26pt,font:zh-kai)
    v(1fr)
    let rows=(( "研 究 生 姓 名：",author),("指导教师姓名、职称：",p("supervisor")),
      ("申 请 者 类 别：",g("applicant_category")),
      ..(if anonymous{()}else{(("申请者学习方式：",g("attendance")),)}),("学　科　门　类：",g("discipline")),("专　业　名　称：",g("major")),
      ("研　究　方　向：",g("research")),("入　学　时　间：",p("admission")))
    align(center,block(width:88%,grid(columns:(auto,1fr),column-gutter:5pt,row-gutter:6pt,align:(right+top,left+top),
      ..rows.map(((k,v))=>(text(k,size:14pt),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),text([#v],size:14pt)))).flatten())))
    v(25mm);cen(if g("date")==""{[年　　月　　日]}else{g("date")},n:16pt,font:zh-sans,w:"bold")
  })
  if g("title_en")!="" or p("author_en")!="" or g("date_en")!=""{leaf({
    v(1fr);cen(g("title_en"),n:22pt,font:latin-serif,w:"bold")
    v(1fr);if p("author_en")!=""{cen(p("author_en"),n:16pt,font:latin-serif);v(16pt)}
    cen(g("date_en"),n:16pt,font:latin-serif);v(1fr)
  })}
  if not anonymous and g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
  else if not anonymous{leaf({
    set par(leading:11pt)
    cen([中南财经政法大学学位论文独创性声明和使用授权声明],n:16pt,font:zh-sans,w:"bold")
    v(22pt);cen([学位论文独创性声明],n:15pt,font:zh-sans,w:"bold");v(12pt)
    [本人所呈交的学位论文，是在导师的指导下，独立进行研究所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写的作品。对本文的研究做出重要贡献的个人和集体，均已在文中标明。]
    parbreak();[本声明的法律后果由本人承担。];v(18pt)
    align(right,[论文作者（签名）：　　　　　　]);v(10pt);align(right,[年　　月　　日])
    v(30pt);cen([学位论文使用授权书],n:15pt,font:zh-sans,w:"bold");v(12pt)
    [本论文作者完全了解学校关于保存、使用学位论文的管理办法及规定，即学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权中南财经政法大学将本学位论文的全部或部分内容编入有关数据库，也可以采用影印、缩印或扫描等复制手段保存或汇编本学位论文。]
    parbreak();[注：保密学位论文，在解密后适用于本授权书。];v(18pt)
    align(right,[论文作者（签名）：　　　　　　]);v(10pt);align(right,[年　　月　　日])
  })}
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:if l==3{face}else{zh-sans},weight:"bold",size:(16pt,15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    align(if l<=2{center}else{left},block(inset:(left:if l>2{2em}else{0pt}),above:if l<=2{24pt}else{6pt},below:if l==1{18pt}else if l==2{6pt}else{0pt},sticky:true,it))
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x)=if x.len()>0{
    block({set par(first-line-indent:2em);strong(tag);x.join("；")})
  }
  let body=nodes(slots.body)
  let fronthead(t,start,toc:false)=context {
    let a=query(start).first(default:none)
    let n=if a==none{1}else{here().page()-a.location().page()+1}
    let z=query(<zuel-abstract-end>)
    let shift=if toc and z.len()>0{counter(page).at(z.last().location()).first()}else{0}
    cen(if calc.odd(n+shift){meta.title}else{t},n:9pt)
  }
  if "abstract" in slots{
    set page(..sheet,header:fronthead([摘要],<zuel-abstract-start>),header-ascent:15mm,footer:folio("1"),footer-descent:10mm,numbering:none)
    counter(page).update(1)
    [#metadata(none)<zuel-abstract-start>];cen([摘要],n:18pt,font:zh-sans,w:"bold");v(18pt);slots.abstract;kw([关键词：],meta.keywords_list)
    [#metadata(none)<zuel-abstract-end>];new()
  }
  if "abstract-en" in slots{
    set page(..sheet,header:fronthead([Abstract],<zuel-english-start>),header-ascent:15mm,footer:folio("I"),footer-descent:10mm,numbering:none)
    counter(page).update(1)
    [#metadata(none)<zuel-english-start>];cen([Abstract],n:18pt,font:latin-sans,w:"bold");v(18pt);slots.at("abstract-en");kw([Key Words: ],meta.keywords_en_list);new()
  }
  if body.any(root){
    set page(..sheet,header:fronthead([目录],<zuel-toc-start>,toc:true),header-ascent:15mm,footer:folio("1"),footer-descent:10mm,numbering:none)
    context {
      let z=query(<zuel-abstract-end>)
      counter(page).update(if z.len()>0{counter(page).at(z.last().location()).first()+1}else{1})
    }
    [#metadata(none)<zuel-toc-start>];cen([目录],n:16pt,font:zh-sans,w:"bold");v(18pt)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:if it.level==1{14pt}else{12pt},font:if it.level==1{zh-sans}else{face})#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context counter(page).at(it.element.location()).first()
    ]))
    outline(title:none,depth:3,indent:2em)
    if g("figure_list")==true{new();outline(title:[插图目录],target:figure.where(kind:image))}
    if g("table_list")==true{new();outline(title:[表格目录],target:figure.where(kind:table))}
    new()
  }
  if "symbols" in slots{
    heading([符号说明],numbering:none);slots.symbols;new()
  }
  set page(..sheet,header:context {
    let hs=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page())
    let x=hs.last(default:none)
    let start=query(<zuel-body-start>).first(default:none)
    let folio=if start==none{1}else{here().page()-start.location().page()+1}
    cen(if calc.odd(folio){meta.title}else if x!=none{
      if x.numbering==none{x.body}else{[第#numbering("一",counter(heading).at(x.location()).first())章　#x.body]}
    }else{[]},n:9pt)
  },header-ascent:15mm,footer:folio("1"),footer-descent:10mm,numbering:none)
  counter(page).update(1)
  [#metadata(none)<zuel-body-start>]
  counter(heading).update(0)
  set figure(gap:6pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:image):set block(above:9pt,below:10pt)
  show figure.where(kind:table):set block(above:6pt,below:8pt)
  show figure.where(kind:"algorithm"): f=>{
    show line:l=>block(above:2pt,below:2pt,l)
    block(above:6pt,below:5pt,f)
  }
  show figure.where(kind:"proof"): f=>block(above:4pt,below:5pt,f)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  let serial=state("zuel-chapter",0)
  let appendix-no=state("zuel-appendix",0)
  let fig-no(n)=if appendix-no.get()>0{[#numbering("A",appendix-no.get())#n]}else{[#calc.max(1,serial.get())-#n]}
  show figure.where(kind:image):set figure(supplement:[图],numbering:fig-no)
  show figure.where(kind:table):set figure(supplement:[表],numbering:fig-no)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:(1fr,)*h.children.len(),
          table.header(table.cell(colspan:h.children.len(),inset:0pt,context if here().page()>f.location().page(){block(above:0pt,below:0pt,inset:(bottom:6pt),cen([续表],n:10.5pt))}),
            table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right,numbering:n=>[(#fig-no(n))])
  show math.equation:set par(leading:0pt)
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):set block(inset:(left:2em),above:6pt,below:6pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote.entry(separator:line(length:38.75mm,stroke:.5pt))
  set footnote(numbering:n=>if n<=20{str.from-unicode(0x245f+n)}
    else if n<=35{str.from-unicode(0x3251 + n - 21)}
    else if n<=50{str.from-unicode(0x32b1 + n - 36)}else{[（#n）]})
  let chapters=0
  for x in body{
    if root(x){
      new()
      if x.body not in ([导论],[绪论],[结论],[研究总结]){
        chapters+=1;serial.update(chapters)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
    }
    let plain=([导论],[绪论],[结论],[研究总结])
    if root(x) and x.body in plain{
      let h=heading(x.body,numbering:none)
      if x.has("label"){[#h#x.label]}else{h}
    }else{x}
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    let labeled=if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{slots.bib_entries.sorted(key: e => e.at("order", default: e.index)).enumerate().map(((i,r))=>(..r,label:[\[#(i + 1)\]]))}
    title([参考文献],render-bib(slots.at("bib_manual", default: none)+oni-bib-default(mode:"hanging",entries:labeled),size:12pt,leading:10pt,entry-spacing:0pt))
  }
  if not anonymous and "publications" in slots{title([在读期间科研成果],text(size:10.5pt,slots.publications))}
  if "appendix" in slots{
    new()
    let appendix=nodes(slots.appendix)
    let a=0
    if not appendix.any(root){
      appendix-no.update(1);counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      heading([附录 A],numbering:none)
    }
    let first=appendix.position(root)
    for (idx,x) in appendix.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        new();a+=1;appendix-no.update(a)
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        let prefix=if idx==first{appendix.slice(0,idx)}else{()}
        if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
        let h=heading([附录 #numbering("A",a)　#x.body],numbering:none)
        let tag=x.at("label",default:none)
        if tag==none{h}else{[#h#tag]};prefix.join()
      }else{x}
    }
  }
  if not anonymous and "acknowledgements" in slots{title([致谢],text(font:zh-fangsong,slots.acknowledgements))}
}
