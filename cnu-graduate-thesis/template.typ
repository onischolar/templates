#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25mm,bottom:20mm,left:25mm,right:20mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let body-sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.75mm,right:31.75mm))
  let chapter(..xs)=if xs.pos().len()==1{[第#numbering("一",xs.pos().first())章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let fmt(loc)={
    let start=query(<cnu-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let folio=context cen(counter(page).display(fmt(here())),n:10.5pt)
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  let phd=g("doctoral")==true
  let pro=g("professional")==true
  let under(x)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.4pt),text(x,size:10.5pt))
  leaf({
    set text(size:10.5pt)
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(auto,29mm,1fr,auto,37mm),align:(x,y)=>if x in (0,3){right+top}else{left+top},row-gutter:5pt,
      [分类号：],under(g("class_code")),[],[密　级：],under(if g("classification")==""{"无"}else{g("classification")}),
      [单位代码：],under([10028]),[],[学　号：],under(p("student_id")))
    v(1fr)
    align(center,image("wordmark.jpg",width:341.5pt,height:75.9pt,fit:"stretch"))
    v(8pt)
    cen(if phd{"博士学位论文"}else{"硕士学位论文"},n:26pt,font:zh-serif,w:"bold")
    v(7pt);cen(if pro{"（专业型）"}else{"（学术型）"},n:16pt)
    v(1fr);cen(meta.title,n:26pt,font:zh-kai)
    if g("subtitle")!=""{v(10pt);cen(g("subtitle"),n:20pt,font:zh-kai)}
    v(1fr)
    let rows=(("研 究 生：",author),("指导教师：",p("advisor")),("学科专业：",g("major")),("学科方向：",g("research")))
    pad(left:130pt,grid(columns:(75pt,75mm),align:(right+top,left+top),column-gutter:10.7pt,row-gutter:10pt,
      ..rows.map(((k,v))=>(text(k,size:15pt),text([#v],size:15pt))).flatten()))
    v(1fr);cen(g("date"),n:15pt)
  })
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      let sign()={v(13pt);[学位论文作者签名：];v(9pt);[指导教师签名：];v(9pt);[日期：　　　年　　月　　日]}
      cen([首都师范大学学位论文原创性声明],n:16pt,w:"bold");v(12pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      sign();v(1fr)
      cen([首都师范大学学位论文授权使用声明],n:16pt,w:"bold");v(12pt)
      [本人完全了解首都师范大学关于收集、保存、使用学位论文的规定，按照有关要求提交学位论文的印刷本和电子版本。首都师范大学有权保留并向国家有关部门或机构送交本论文的复印件和扫描件，允许论文被查阅和借阅。本人授权首都师范大学在本人学位论文著作权保护期内享有复制权、发行权、汇编权、翻译权、信息网络传播权及上述权利的转授权，可以将学位论文的全部或部分内容编入有关数据库进行检索和传播，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。]
      sign();v(1fr)
    })}
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:face,weight:"bold",size:(22pt,16pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:(17pt,13pt,12pt).at(l - 1,default:8pt),below:(16.5pt,13pt,3.2pt).at(l - 1,default:8pt),sticky:true,it))
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep)=if x.len()>0{
    v(9pt);block({set par(first-line-indent:0pt,justify:false);tag;x.join(sep)})
  }
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let body=nodes(slots.body)
  set page(..sheet,header:none,footer:folio,footer-descent:3mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{title([摘要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
  if "abstract-en" in slots{
    title(text([Abstract],font:latin-serif),{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")})
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #it.body()#h(.4em)#box(width:1fr,it.fill)#h(.4em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  if body.any(root){
    title([目录],outline(title:none,depth:3,indent:2em),listed:false)
    title([图目录],{
      outline(title:none,target:figure.where(kind:image))
      v(19pt);cen([表目录],n:22pt,w:"bold")
      outline(title:none,target:figure.where(kind:table))
    })
  }
  if "symbols" in slots{title([符号说明],slots.symbols)}
  new()
  set page(..body-sheet,header:none,footer:folio,footer-descent:7.9mm,numbering:none)
  counter(page).update(1);[#metadata(none)<cnu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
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
          let h=heading([附录#numbering("一",i)：#x.body],level:2,numbering:none)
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
    heading([附录：],numbering:none)
    series(xs,app:true)
  }
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
}
