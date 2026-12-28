#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.7mm,right:31.7mm))
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)=numbering("1.1",..xs.pos())
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let fmt(loc)={
    let start=query(<shnu-undergrad-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let folio=context cen(counter(page).display(fmt(here())),n:9pt)
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let title-cn=if g("subtitle")==""{meta.title}else{[#meta.title#linebreak()——#g("subtitle")]}
  let under(x,f:face,n:14pt)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.4pt),
    text([#x],font:f,size:n))
  leaf({
    v(14mm);cen([本 科 毕 业 论 文（设 计）],n:28pt,font:zh-sans,w:"bold")
    v(1fr);align(center,image("wordmark.jpg",width:75.37mm));v(1fr)
    grid(columns:(auto,1fr),column-gutter:4pt,row-gutter:8pt,
      text([题目（中文）：],font:zh-sans,size:15pt),under(title-cn,f:zh-sans,n:15pt),
      text([　　（英文）：],font:zh-sans,size:15pt),under(g("title_en"),f:latin-serif))
    v(1fr)
    let rows=(("学　　院",p("department")),("年级专业",p("major")),("学生姓名",author),
      ("学　　号",p("student_id")),("指导教师",p("advisor")))
    align(center,grid(columns:(auto,79mm),column-gutter:10pt,row-gutter:12pt,
      ..rows.map(((k,v))=>(text(k,size:14pt),under(v))).flatten()))
    v(1fr);cen([#text([完 成 日 期],size:16pt,weight:"bold")　#g("date")],n:14pt)
  })
  set page(..sheet,header:none,footer:folio,footer-descent:8mm,numbering:none)
  counter(page).update(1)
  if not anonymous{
    if p("statement_pdf")!=""{
      page(..sheet,header:none,footer:folio,footer-descent:8mm,numbering:none,
        background:image("/"+p("statement_pdf").trim("/",at:start),page:1,width:100%,height:100%))[]
    }else{
      set par(spacing:0pt)
      v(15mm);cen([上海师范大学本科毕业论文（设计）#linebreak()诚信声明],n:18pt,w:"bold")
      v(16pt)
      {
        set text(size:14pt);set par(leading:8pt)
        [本人郑重声明：所呈交的毕业论文（设计）《#meta.title》是本人在指导教师的指导下，进行研究工作所取得的成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式注明。本论文（设计）不包含任何其他个人或集体已经发表或撰写过的作品成果。所用软件工具（含AI工具）在本论文（设计）中仅用于辅助性工作，论文核心观点、研究结论及原创性内容均由本人独立完成，未通过软件工具生成论文主体内容或伪造研究数据。]
        parbreak()
        [本人完全意识到本声明应承担的法律责任。]
        v(30pt)
        align(right,[作者签名：　　　　　#linebreak()日期：　　　年　　月　　日])
      }
    }
    pagebreak(weak:true)
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:if l<=4{latin-serif.slice(0, -2) + zh-sans}else{face},weight:if l<=4{"bold"}else{"regular"},size:(16pt,15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:0pt,below:0pt,sticky:true,[
      #if l>=3{h(if it.numbering!=none{8.5mm}else{2em})}#it
    ]))
  }
  show quote.where(block:true): it=>block(inset:(x:2em),{
    set text(font:zh-fangsong,size:12pt)
    set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
    it.body
    if it.attribution!=none{align(right,it.attribution)}
  })
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep,f,n)=if x.len()>0{
    block({set par(first-line-indent:0pt,justify:false,leading:20pt-n);text(tag,font:f,size:14pt,weight:"bold");text(x.join(sep),size:n)})
  }
  let body=nodes(slots.body)
  if "abstract" in slots{
    cen([摘要],n:16pt,font:zh-sans,w:"bold")
    slots.abstract;kw([关键词：],meta.keywords_list,"；",zh-sans,12pt)
  }
  if "abstract-en" in slots{
    if g("separate_abstracts")==true{new()}else{v(20pt)}
    cen([Abstract],n:16pt,font:latin-serif,w:"bold")
    {set text(font:latin-serif,size:14pt);set par(leading:6pt);slots.at("abstract-en")}
    kw([Keywords: ],meta.keywords_en_list,"；",latin-serif,14pt)
  }
  if body.any(root){
    new();cen([目　录],n:16pt,font:zh-sans,w:"bold");v(20pt)
    show outline.entry:it=>block(above:0pt,below:0pt,{
      set par(first-line-indent:0pt,leading:8pt)
      link(it.element.location(),it.indented(it.prefix(),[
        #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
      ]))
    })
    outline(title:none,depth:3,indent:1em);new()
  }
  new();counter(page).update(1);[#metadata(none)<shnu-undergrad-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:(1fr,)*h.children.len(),
          table.header(table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right,numbering:n=>[（#n）])
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote.entry(separator:line(length:52.5mm,stroke:1pt))
  body.join()
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();heading([参考文献],numbering:none);v(17.65pt)
    {set text(font:zh-fangsong);render-bib(slots.bibliography,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:7.4mm)}
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots{
    title([附录],{
      v(12.15pt)
      set text(font:zh-fangsong,size:10.5pt)
      set par(leading:5.25pt)
      render-appendix(slots.appendix)
    })
  }
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
}
