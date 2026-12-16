#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let priv(k)=if blind{""}else{g(k)}
  let m=(left:30mm,right:30mm,top:30mm,bottom:30mm)
  let folio(n)=align(center,text(counter(page).display(n),font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt))
  let new()=pagebreak(weak:true)
  let leaf(c)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let fit(c,n,f:zh-serif,w:"regular",step:none,a:center)={
    set text(font:f,size:n,weight:w,top-edge:n,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:if step==none{6pt}else{step - n},spacing:0pt,justify:false)
    align(a,c)
  }
  let form(items,labelwidth,fieldwidth,size,font:zh-serif,stroke:false,gap:6pt) = {
    set text(font:font,size:size,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    grid(columns:(labelwidth,fieldwidth),column-gutter:5pt,row-gutter:gap,align:left+horizon,
      ..items.map(((a,b))=>(box(a),block(width:100%,inset:(bottom:2pt),stroke:if stroke{(bottom:.75pt)}else{none},if b==""{[ ]}else{b}))).flatten())
  }
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11.3pt,spacing:11.3pt,justify:true)
  leaf({
    v(26pt)
    if not blind{
      let info=((([学号],priv("student_id")),([年级],priv("cohort")))).filter(x=>x.last()!="")
      if info.len()>0{align(right,pad(right:73.5pt,form(info,26pt,88.5pt,10.5pt,font:zh-sans,stroke:true,gap:9pt)))}
      else{v(37pt)}
    }else{v(37pt)}
    v(.7fr)
    align(left,pad(left:17.1pt,image("assets/hhu-lockup.jpeg",width:126.75mm)))
    v(.63fr)
    fit([本科毕业论文],26pt)
    v(.56fr)
    fit(meta.title,22pt,f:zh-sans,w:"bold",step:32pt)
    v(.52fr)
    let who=names.join("、")
    let items=if blind{(([专　　业],g("major")),)}else{
      (([专　　业],g("major")),([姓　　名],who),([指导教师],priv("advisor")),([评 阅 人],priv("reviewer")))
    }
    align(center,block(width:270pt,form(items.filter(x=>x.last()!=""),61pt,151pt,15pt,stroke:true,gap:13.5pt)))
    v(.66fr)
    if g("date")!=""{fit(g("date"),15pt);v(14pt)}
    fit([中国　南京],15pt)
    v(.42fr)
  })
  leaf({
    v(.23fr)
    fit([BACHELOR'S DEGREE THESIS#linebreak()OF HOHAI UNIVERSITY],22pt,f:latin-serif,w:"bold",step:31.5pt)
    v(1fr)
    fit(g("title_en"),22pt,f:latin-serif,w:"bold",step:31.5pt)
    v(1fr)
    let items=((([College :],priv("department")),([Subject :],g("subject_en"))) +
      if blind{()}else{(([Name :],priv("author_en")),([Directed by :],priv("advisor_en")))})
    align(left,pad(left:126pt,form(items.filter(x=>x.last()!=""),77pt,206pt,14pt,font:latin-serif,gap:13.5pt)))
    v(.76fr)
    fit([NANJING CHINA],18pt,f:latin-serif)
    v(1.03fr)
  })
  if not blind {
    if priv("statement_pdf")!=""{
      oni-embed-pdf-pages(priv("statement_pdf"),pages:(1,))
    }else{
      leaf({
        v(52pt)
        fit([郑 重 声 明],22pt,w:"bold")
        v(50pt)
        set text(size:14pt,top-edge:14pt)
        set par(leading:9.3pt,spacing:9.3pt)
        [本人呈交的毕业论文，是在导师的指导下，独立进行研究工作所取得的成果，所有数据、图片资料真实可靠。尽我所知，除文中已经注明引用的内容外，本设计（论文）的研究成果不包含他人享有著作权的内容。对本设计（论文）所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确的方式标明。本设计（论文）的知识产权归属于培养单位。]
        v(131pt)
        grid(columns:(71pt,98pt,50pt,39pt,105pt),align:left+horizon,
          [本人签名：],line(length:100%,stroke:.75pt),[],[日期：],line(length:100%,stroke:.75pt))
      })
    }
    if g("duplex",d:true){leaf([])}
  }
  set heading(numbering:(..a)=>{
    let seq=a.pos()
    if seq.len()==1{[第 #seq.first() 章]}else{numbering("1.1",..seq)}
  })
  show heading:set text(font:zh-sans,size:12pt,weight:"bold",top-edge:12pt,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:8pt,spacing:0pt,justify:false)
  show heading:set block(sticky:true,above:12pt,below:10pt)
  show heading.where(level:1):set text(size:18pt,top-edge:18pt)
  show heading.where(level:1):set block(above:18.64pt,below:11.65pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:14pt,top-edge:14pt)
  let section(c,b,list:true)={new();heading(c,numbering:none,outlined:list);b}
  let words(tag,x)=if x.len()>0{
    v(11.3pt)
    block({set par(first-line-indent:(amount:2em,all:true));strong(tag);x.join("；")})
  }
  set page(paper:"a4",margin:m,header:none,footer:context {
    let end=query(<hhu-toc-end>).first(default:none)
    if end==none or here().page()<=end.location().page(){folio("I")}
  },footer-descent:24.55pt,numbering:"I")
  counter(page).update(1)
  let body=slots.body
  let listnodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let nodes=listnodes(body)
  let root(n)=n.func()==heading and n.at("depth",default:1)==1 and n.at("outlined",default:true)
  if "abstract" in slots{
    v(55pt)
    heading([摘　要],numbering:none)
    v(20pt)
    slots.abstract
    words([关键词：],meta.keywords_list)
  }
  if "abstract-en" in slots{
    new()
    v(9.6pt)
    show heading:set text(font:latin-serif,weight:"bold")
    set text(font:latin-serif,lang:"en")
    heading([ABSTRACT],numbering:none)
    v(44pt)
    slots.at("abstract-en")
    words([Key words: ],meta.keywords_en_list)
  }
  if "abstract" in slots or "abstract-en" in slots or nodes.any(root) {
    new()
    v(25pt)
    heading([目　录],numbering:none)
    show outline.entry:it=>link(it.element.location(),block(below:if it.level==1{10pt}else{11.3pt},{
      set text(font:zh-serif,size:if it.level==1{14pt}else{12pt},weight:if it.level==1{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:8pt,spacing:0pt,justify:false)
      it.indented(it.prefix(),[#it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)#it.page()])
    }))
    outline(title:none,depth:3,indent:0pt)
    [#metadata(none)<hhu-toc-end>]
    if "abstract" in slots and "abstract-en" in slots and g("duplex",d:true) and not blind{
      pagebreak(to:"odd",weak:true)
    }else{new()}
  }
  let head={
    fit([河海大学本科毕业论文],9pt)
    v(-7.6pt)
    line(length:100%,stroke:.75pt)
  }
  set page(header:head,header-ascent:28.8pt,footer:context folio("1"),numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  show ref:it=>{
    let target=it.element
    if target!=none and target.func()==heading and target.numbering==none{link(target.location(),target.body)}else{it}
  }
  show super:it=>{
    let parts=it.body.at("children",default:(it.body,))
    let raw=parts.map(x=>x.at("text",default:"")).join()
    if parts.all(x=>x.fields().keys().contains("text")) and raw.match(regex("^\\[[0-9]+\\](?:[,-–]\\[[0-9]+\\])+$"))!=none{
      super(raw.replace(regex("\\]([,-–])\\["),m=>m.captures.first()))
    }else{it}
  }
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:it=>{
    show regex("[A-Za-z0-9]+"):set text(font:latin-serif)
    it
  }
  show figure.caption:set text(font:zh-sans,size:10.5pt,weight:"bold",top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:0pt,justify:false)
  show table:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5.4pt,spacing:0pt)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:2.2pt))
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        table(columns:t.columns,align:t.align,table.header(table.hline(stroke:1.4pt),..h.children,table.hline(stroke:.7pt)),
          ..t.children.slice(1),table.hline(stroke:1.4pt))
      }else{t}
    }
    f
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let series(x,k,pat) = {
    set figure(numbering:n=>numbering(pat,k,n))
    set math.equation(numbering:n=>[（#numbering(pat,k,n)）],supplement:[式])
    x
  }
  let n=0
  let seen=false
  for x in nodes {
    if root(x){
      if seen{new()}
      v(30pt);n+=1;reset();x
    }else{
      series(x,calc.max(1,n),"1.1")
    }
    if x.func()!=metadata{seen=true}
  }
  if slots.bibliography!=none and slots.bibliography!=[] {
    section([参考文献],pad(left:24pt,render-bib(slots.bibliography,size:12pt,leading:11.3pt,entry-spacing:11.3pt)))
  }
  if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if "appendix" in slots{
    let items=listnodes(slots.appendix)
    let ax=0
    let start(i,c,tag:none)={
      new();reset()
      let h=heading(if c==none{[附录 #numbering("A",i)]}else{[附录 #numbering("A",i)　#c]},numbering:none)
      if tag==none{h}else{[#h#tag]}
    }
    if not items.any(root){ax=1;start(ax,none)}
    for x in items{
      if root(x){ax+=1;start(ax,x.body,tag:x.at("label",default:none))}
      else{series(x,calc.max(1,ax),"A.1")}
    }
  }
}
