#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25.4mm,bottom:25.4mm,left:31.7mm,right:31.7mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)=if xs.pos().len()==1{[第#numbering("一",xs.pos().first())章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let fmt(loc)={
    let start=query(<shnu-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let chapter(..x)={
    let a=x.pos();let n=a.last()
    if g("humanities")==true{
      if a.len()==1{[第#numbering("一",n)章]}
      else if a.len()==2{[第#numbering("一",n)节]}
      else if a.len()==3{numbering("一",n)}
      else{[（#numbering("一",n)）]}
    }else if a.len()==1{[第#n 章]}else{numbering("1.1",..a)}
  }
  let folio=context align(if calc.odd(here().page()){right}else{left},text(counter(page).display(fmt(here())),font:latin-serif,size:10.5pt))
  let hdr=context {
    let current=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).last(default:none)
    if current!=none{cen(current.body,n:10.5pt)}
  }
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let doctoral=g("doctoral")==true
  let degree=if doctoral{"博士"}else{"硕士"}
  let pro=g("professional")==true
  let subtitle=g("subtitle")
  let title-cn=if subtitle==""{meta.title}else{[#meta.title#linebreak()——#subtitle]}
  let under(x)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.45pt),text([#x],font:latin-serif.slice(0, -2) + zh-sans,size:14pt))
  page(..sheet,header:none,footer:none,numbering:none,
    fill:if anonymous or g("colored_cover")==false{none}else if doctoral{rgb("#f7e6a0")}else{rgb("#b9d6ed")},
    {
      set par(spacing:0pt)
      align(right,text([学校代码：10270],size:10.5pt))
      v(10mm);align(center,image("wordmark.png",width:101.18mm));v(1fr)
      cen(degree+"学位论文",n:40pt,font:zh-fangsong);v(5pt)
      cen(if pro{"（专业学位）"}else{"（学术学位）"},n:22pt,font:zh-fangsong,w:"bold");v(9pt)
      cen(title-cn,n:16pt,font:zh-sans);v(7pt);cen(g("title_en"),n:16pt,font:latin-serif.slice(0, -2) + zh-sans)
      v(1fr)
      let rows=(("学生姓名：",author),("学　　 号：",p("student_id")),("导师姓名：",p("advisor")),
        (if pro{"专业领域："}else{"学科专业："},g("major")),("研究方向：",g("research")),("培养单位：",g("department")))
      align(center,grid(columns:(auto,81mm),column-gutter:5pt,row-gutter:11pt,
        ..rows.map(((k,v))=>(text(k,font:zh-sans,size:14pt),under(v))).flatten()))
      v(1fr);cen(g("date"),n:16pt,font:zh-sans)
    })
  if not anonymous{
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))}
    else{leaf({
      v(10mm);cen([学位论文独创性声明],n:16pt,w:"bold");v(12pt)
      text([本论文是我个人在导师指导下进行的研究工作及取得的研究成果。论文中除了特别加以标注和致谢的地方外，不包含其他人或机构已经发表或撰写过的研究成果。其他同志对本研究的启发和所做的贡献均已在论文中做了明确的声明并表示了谢意。],size:14pt)
      v(12pt);align(right,[作者签名：　　　　　　　日期：　年　月　日]);v(24mm)
      cen([学位论文使用授权声明],n:16pt,w:"bold");v(12pt)
      text([本人完全了解上海师范大学有关保留、使用学位论文的规定，即：学校有权保留送交论文的复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容，可以采用影印、缩印或其它手段保存论文。暂缓出版的论文在公开后遵守此规定。],size:14pt)
      v(12pt);align(right,[作者签名：　　　　　导师签名：　　　　　日期：　年　月　日])
    })}
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:latin-serif.slice(0, -2) + zh-sans,weight:"bold",size:(16pt,15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:6pt,below:6pt,sticky:true,it))
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep)=if x.len()>0{
    v(12pt);block({set par(first-line-indent:0pt,justify:false);strong(tag);x.join(sep)})
  }
  let body=nodes(slots.body)
  set page(..sheet,header:hdr,header-ascent:10mm,footer:folio,footer-descent:8mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{title([摘要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
  if "abstract-en" in slots{title([Abstract],{slots.at("abstract-en");kw([Key Words: ],meta.keywords_en_list,"; ")})}
  if "foreword" in slots{title([前言],slots.foreword)}
  show outline.entry:it=>block(above:0pt,below:0pt,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
    link(it.element.location(),it.indented(it.prefix(),[
      #it.body()#h(.4em)#box(width:1fr,it.fill)#h(.4em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
    ]))
  })
  if body.any(root){title([目录],outline(title:none,depth:2,indent:1em))}
  if g("catalogs")==true{
    title([插图清单],outline(title:none,target:figure.where(kind:image)))
    title([附表清单],outline(title:none,target:figure.where(kind:table)))
  }
  if "symbols" in slots{title([缩写和符号清单],slots.symbols)}
  if "glossary" in slots{title([术语表],slots.glossary)}
  new();counter(page).update(1);[#metadata(none)<shnu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure: set block(above:6pt,below:6pt)
  show math.equation: set block(above:6pt,below:6pt)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"regular")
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
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right,numbering:n=>[（#n）])
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote.entry(separator:line(length:52.5mm,stroke:1pt))
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let series(xs,app:false)={
    let i=0
    for x in xs{
      if root(x){
        if not app{new()}
        i+=1
        counter(math.equation).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
        if app{
          let h=heading([附录#numbering("A",i)　#x.body],level:1,numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
        }else{x}
      }else{
        let j=calc.max(i,1)
        let f=if app{"A-1"}else{"1-1"}
        set math.equation(numbering:k=>[（#numbering(f,j,k)）])
        set figure(numbering:k=>numbering(f,j,k))
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();heading([参考文献],numbering:none)
    render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:0pt)
  }
  if "appendix" in slots{
    new()
    let xs=nodes(slots.appendix)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    let k=xs.position(root)
    if k==none{heading([附录],numbering:none);series(xs,app:true)}
    else{
      let prefix=xs.slice(0,k)
      let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
      series(anchor+(xs.at(k),)+prefix+xs.slice(k+1),app:true)
    }
  }
  if not anonymous and "publications" in slots{title([攻读学位期间取得的研究成果],slots.publications)}
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
}
