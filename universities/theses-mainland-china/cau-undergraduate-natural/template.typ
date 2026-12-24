#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=if names.len()==0{""}else{names.join("、")}
  let priv(k)=if blind{""}else{g(k)}
  let margin=(left:30mm,right:25mm,top:30mm,bottom:25mm)
  let new()=pagebreak(weak:true)
  let mid(c,n:12pt,f:zh-serif,w:"regular")={
    set text(size:n,font:f,weight:w,top-edge:.85em,bottom-edge:.15em)
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    align(center,c)
  }
  let leaf(c)=page(paper:"a4",margin:margin,header:none,footer:none,numbering:none,c)
  let embed(k)=if priv(k)!=""{
    oni-embed-pdf-pages(g(k),pages:range(1,calc.max(1,calc.floor(g(k.split("_").first()+"_pages",d:1)))+1))
  }
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    v(.45fr)
    align(center,image("assets/cau-cover.jpeg",width:114mm,height:20mm,fit:"stretch"))
    v(.65fr)
    mid([本科生毕业论文（设计）],n:28pt,f:zh-sans,w:"bold")
    v(.55fr)
    mid(meta.title,n:22pt,f:zh-sans,w:"bold")
    if g("subtitle")!=""{v(7pt);mid(g("subtitle"),n:18pt,f:zh-sans,w:"bold")}
    if g("title_en")!=""{v(10pt);mid(g("title_en"),n:16pt,f:latin-serif,w:"bold")}
    v(.62fr)
    let pairs=(("学 生 姓 名",who),("指 导 教 师",priv("advisor")),("合作指导教师",priv("coadvisor")),
      ("专 业 名 称",g("major")),("所 在 学 院",g("department"))).filter(x=>x.last()!="")
    if pairs.len()>0{
      set text(size:14pt,top-edge:.85em,bottom-edge:.15em)
      align(center,block(width:123mm,grid(columns:(42mm,1fr),row-gutter:7pt,column-gutter:2mm,
        align:left+horizon,..pairs.map(((k,v))=>(box([#k：]),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:1.5pt),v))).flatten())))
    }
    v(.85fr)
    if g("date")!=""{mid(g("date"),n:14pt)}
  })
  if not blind {
  if priv("statement_pdf")!=""{
    embed("statement_pdf")
  }else{
    leaf({
      set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true))
      v(22pt)
      mid([原创性声明],n:16pt,f:zh-sans)
      v(20pt)
      [本人郑重声明：所呈交的毕业论文（设计），是本人在导师的指导下，独立进行研究工作所取得的成果。尽我所知，除文中已经注明引用的内容外，本论文（设计）不含任何其他个人或集体已经发表或撰写过的作品成果，不包含使用生成式人工智能直接生成的内容，也不包含本人为获得中国农业大学或其他教育机构的学位或证书而使用过的材料。对本文的研究做出重要贡献的个人和集体，均已在文中作了明确说明。]
      v(44pt)
      align(left,[本人签名：　　　　　　　　　　年　　月　　日])
    })
  }
  embed("task_pdf")}
  let footer(n)=context mid(counter(page).display(n),n:9pt)
  set page(paper:"a4",margin:margin,header:none,footer:footer("I"),footer-descent:12.2pt,numbering:"I")
  counter(page).update(1)
  set heading(numbering:(..a)=>{
    let seq=a.pos()
    if seq.len()==1{[第#numbering("一",seq.first())章]}else{numbering("1.1",..seq)}
  })
  show heading:set text(size:12pt,top-edge:12pt,bottom-edge:0pt,font:zh-sans)
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
  show heading:set block(sticky:true,above:20pt,below:20pt)
  show heading.where(level:1):set text(size:16pt,top-edge:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:14pt,top-edge:14pt)
  let section(c,b,list:true)={new();heading(c,numbering:none,outlined:list);b}
  let kws(tag,words,sep)=if words.len()>0{
    v(8pt);block({set par(first-line-indent:0pt);strong(tag);words.join(sep)})
  }
  if "abstract" in slots {
    section([摘　要],{slots.abstract;kws([关键词：],meta.keywords_list,"，")},list:false)
  }
  if "abstract-en" in slots {
    show heading:set text(font:latin-serif,weight:"bold")
    set text(font:latin-serif,lang:"en")
    section([Abstract],{slots.at("abstract-en");kws([Key words: ],meta.keywords_en_list,", ")},list:false)
  }
  let body=slots.body
  let nodes=if body.func()==[].func(){body.children}else{(body,)}
  if "abstract" in slots or nodes.any(n=>n.func()==heading){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:if it.level==1{14pt}else{12pt},font:zh-serif)
      #h(.4em)#box(width:1fr,it.fill)#h(.4em)#it.page()
    ]))
    section([目　录],outline(title:none,depth:2,indent:1.25em),list:false)
  }
  if g("show_lists",d:false){
    context {
      if query(figure.where(kind:image)).len()>0{section([插图清单],outline(target:figure.where(kind:image),title:none),list:false)}
      if query(figure.where(kind:table)).len()>0{section([附表清单],outline(target:figure.where(kind:table),title:none),list:false)}
    }
  }
  if "symbols" in slots {section([主要符号和术语表],slots.symbols,list:false)}
  new()
  let heading-name=context {
    let page-no=here().page()
    let same=query(heading.where(level:1)).filter(h=>h.location().page()==page-no)
    let h=if same.len()>0{same.first()}else{query(heading.where(level:1).before(here())).at(-1,default:none)}
    if h==none{[]}
    else if h.numbering==none{h.body}
    else{[#numbering(h.numbering,..counter(heading).at(h.location()))　#h.body]}
  }
  let head={
    set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    grid(columns:(auto,1fr),column-gutter:3mm,[中国农业大学本科生毕业论文（设计）],align(right,heading-name))
    v(6.1pt);line(length:100%,stroke:3pt)
    v(2.6pt);line(length:100%,stroke:.75pt)
  }
  set page(header:head,header-ascent:3.15mm,footer:footer("1"),numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  show ref:it=>{
    let target=it.element
    if target!=none and target.func()==heading and target.numbering==none{link(target.location(),target.body)}else{it}
  }
  set footnote(numbering:n=>context {
    let here-notes=query(footnote).filter(f=>f.location().page()==here().page())
    let start=if here-notes.len()>0{counter(footnote).at(here-notes.first().location()).at(0,default:n)}else{n}
    let k=calc.max(1,n - start + 1)
    if k<=20{str.from-unicode(9311+k)}else{numbering("1",k)}
  })
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:set text(size:10.5pt,font:zh-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(center)
  show table:set text(size:10.5pt,font:zh-serif)
  show table:set par(first-line-indent:0pt,leading:5pt)
  set table(stroke:none,align:center+horizon,inset:4pt)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        table(columns:t.columns,align:t.align,table.header(table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.75pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  let reset-series()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let root(n)=n.func()==heading and n.at("depth",default:1)==1 and n.at("outlined",default:true)
  let display(items)={
    let n=0
    for x in items {
      if root(x){new();reset-series();n+=1;x}else{
        let chapter=calc.max(1,n)
        set figure(numbering:k=>numbering("1-1",chapter,k))
        set math.equation(numbering:k=>[(#numbering("1-1",chapter,k))],supplement:[式])
        x
      }
    }
  }
  display(nodes)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:3pt))
  }
  if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if "appendix" in slots{
    let a=slots.appendix
    let contents=if a.func()==[].func(){a.children}else{(a,)}
    let n=0
    let start(i,body,tag:none,prefix:())={
      new()
      reset-series()
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      let letter=numbering("A",i)
      let h=heading(if body==none{[附录 #letter]}else{[附录 #letter　#body]},numbering:none)
      if tag==none{h}else{[#h#tag]}
      {set figure(numbering:k=>numbering("A-1",i,k));set math.equation(numbering:k=>[(#numbering("A-1",i,k))],supplement:[式]);prefix.join()}
    }
    if not contents.any(root){n=1;start(n,none)}
    let first=contents.position(root)
    for (idx,x) in contents.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){n+=1;start(n,x.body,tag:x.at("label",default:none),prefix:if idx==first{contents.slice(0,idx)}else{()})}else{
        let number=calc.max(1,n)
        set figure(numbering:k=>numbering("A-1",number,k))
        set math.equation(numbering:k=>[(#numbering("A-1",number,k))],supplement:[式])
        x
      }
    }
  }
  if not blind and ("biography" in slots or "achievements" in slots) {
    section([作者简介],{
      if "biography" in slots{slots.biography}
      if "achievements" in slots{slots.achievements}
    })
  }
}
