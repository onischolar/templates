#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25.4mm,bottom:25.4mm,left:25mm,right:25mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)={
    let levels=xs.pos();let n=levels.last()
    if levels.len()==1{[#numbering("一",n)、]}
    else if levels.len()==2{[（#numbering("一",n)）]}
    else if levels.len()==3{[#n. ]}
    else if levels.len()==4{[（#n）]}
    else{numbering("1.1",..levels)}
  }
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let folio=context cen(counter(page).display("1"),n:10.5pt)
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  let line-field(x)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.45pt),cen(x,n:16pt))
  leaf({
    if not anonymous{align(center,image("wordmark.png",width:70%))}
    v(8mm);cen([本科生毕业论文（设计）],n:36pt,w:"bold")
    v(1fr);cen(meta.title,n:22pt,font:zh-sans,w:"bold")
    v(1fr)
    let rows=(("学生姓名：",author),("学　　号：",p("student_id")),("学　　院：",p("department")),
      ("专　　业：",p("major")),("指导教师：",p("advisor")),("日　　期：",g("date")))
    align(center,grid(columns:(auto,62mm),column-gutter:5pt,row-gutter:9pt,
      ..rows.map(((k,v))=>(text(k,size:16pt),line-field(v))).flatten()))
    v(.7fr)
  })
  if not anonymous{
    for k in ("proposal_pdf","guidance_pdf","midterm_pdf","recommend_pdf","defense_pdf"){
      if g(k)!=""{oni-embed-pdf-pages(g(k),pages:(1,))}
    }
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:face,weight:if l<=2{"bold"}else{"regular"},size:if l==1{14pt}else{12pt})
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(inset:(left:if l>1 and it.numbering!=none{2em}else{0pt}),above:if l==1{12pt}else{0pt},below:if l==1{12pt}else{0pt},sticky:true,it))
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep)=if x.len()>0{
    block(inset:(left:2em),{set par(first-line-indent:0pt);strong(tag);x.join(sep)})
  }
  let body=nodes(slots.body)
  set page(..sheet,header:none,footer:folio,footer-descent:6mm,numbering:none)
  if "abstract" in slots or "abstract-en" in slots or body.any(root){counter(page).update(1)}
  if "abstract" in slots{
    cen([内 容 摘 要],n:16pt,w:"bold");v(12pt)
    slots.abstract;kw([关键词：],meta.keywords_list,"　　");new()
  }
  if "abstract-en" in slots{
    cen([ABSTRACT],n:12pt,font:latin-serif,w:"bold");v(12pt)
    slots.at("abstract-en");kw([KEYWORDS: ],meta.keywords_en_list.map(lower),"    ");new()
  }
  if body.any(root){
    cen([目　　录],n:16pt,w:"bold");v(12pt)
    show outline.entry:it=>block(above:8pt,below:0pt,{
      set text(size:14pt,weight:if it.level==1{"bold"}else{"regular"})
      set par(leading:8pt,spacing:8pt,first-line-indent:0pt)
      link(it.element.location(),it.indented(it.prefix(),[
        #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context counter(page).at(it.element.location()).first()
      ]))
    })
    outline(title:none,depth:2,indent:2em);new()
  }
  counter(page).update(1)
  cen(meta.title,n:15pt,w:"bold");v(12pt)
  counter(heading).update(0)
  set figure.caption(separator:h(2em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(kind:table):set align(left)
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
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right,numbering:n=>[（#n）])
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote.entry(separator:line(length:52.5mm,stroke:1pt))
  slots.body
  if slots.bibliography!=none and slots.bibliography!=[]{
    let refs=slots.bib_entries
    let ordered=refs.filter(x=>x.lang=="zh")+refs.filter(x=>x.lang!="zh")
    let labeled=ordered.enumerate().map(((i,r))=>(..r,label:[［#(i + 1)］]))
    title([参考文献],render-bib(slots.at("bib_manual", default: none)+if labeled.len()>0{oni-bib-default(mode:"hanging",entries:labeled)}else{[]},size:12pt,leading:10pt,entry-spacing:10pt))
  }
  let declaration=[中央财经大学本科毕业论文（设计）原创性声明]
  if not anonymous{
    if g("statement_pdf")!=""{
      new()
      let path=g("statement_pdf")
      let artwork=image(if path.starts-with("/"){path}else{"/"+path},page:1,width:100%,height:100%,fit:"stretch")
      page(..sheet,background:artwork,header:none,footer:folio,footer-descent:6mm,numbering:none,{
        hide(heading(declaration,numbering:none))
      })
    }else{
      title(declaration,{
        [本人郑重声明：所提交的毕业论文（设计）《#meta.title》，是本人在指导老师的指导下独立进行研究工作所取得的成果。除文中已经注明引用的内容外，不含任何其他个人或集体已经发表或撰写过的作品成果，不存在购买、由他人代写、剽窃和伪造数据等作假行为。对本文研究/设计做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果，如违反有关规定或上述声明，愿意承担由此产生的一切后果。]
        v(30pt);[论文作者签名：　　　　　　签字日期：　年　月　日]
        v(40pt);cen([本科毕业论文（设计）版权使用授权书],n:14pt,w:"bold");v(12pt)
        [本人完全了解中央财经大学有权保留并向国家有关部门或机构送交本论文的复印件和磁盘，允许论文被查阅和借阅。本人授权中央财经大学可以将本人的毕业论文（设计）的全部或部分内容编入有关数据库进行检索和传播，可以采用影印、缩印或扫描等复制手段保存、汇编论文。]
        v(30pt);[论文作者签名：　　　　　　　导师签名：]
        v(10pt);[签字日期：　年　月　日　　　 签字日期：　年　月　日]
      })
    }
    if "acknowledgements" in slots{title([致 谢],slots.acknowledgements)}
  }
  if "appendix" in slots{
    new();let n=0
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1")
    set figure(numbering:k=>numbering("A1",calc.max(1,counter(heading).get().first()),k))
    set math.equation(numbering:k=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),k))])
    let xs=nodes(slots.appendix)
    if not xs.any(root){heading([附录 A],numbering:none);counter(heading).update(1)}
    let first=xs.position(root)
    for (idx,x) in xs.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        if n>0{new()}
        let prefix=if idx==first{xs.slice(0,idx)}else{()}

        n+=1
        counter(heading).update(n - 1)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let h=heading(x.body,numbering:k=>[附录 #numbering("A",k)：],supplement:[节])
        let tag=x.at("label",default:none)
        if tag==none{h}else{[#h#tag]}
        counter(heading).update((n,0));prefix.join()
      }else{x}
    }
  }
}
