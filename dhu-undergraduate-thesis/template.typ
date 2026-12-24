#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.75mm,right:31.75mm))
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
    set par(first-line-indent:0pt,spacing:6pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let fmt(loc)={
    let start=query(<dhu-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let folio=context cen(counter(page).display(fmt(here())),n:9pt)
  let running=align(right,{
    set par(first-line-indent:0pt,justify:false,spacing:3pt,leading:3pt)
    text(meta.title,font:zh-strong,size:9pt)
  })
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt,justify:true)
  let under(x)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.4pt),cen(x,n:15pt))
  let subtitle=g("subtitle")
  let title-cn=if subtitle!=""{[#meta.title#linebreak()——#subtitle]}else{meta.title}
  leaf({
    v(12mm);align(center,image("wordmark.png",width:86.45mm))
    v(1fr);cen(title-cn,n:22pt,font:zh-sans,w:"bold")
    v(10pt);cen(g("title_en"),n:15pt,font:latin-serif,w:"bold")
    v(1fr)
    let rows=(("学　　院：",p("department")),("专　　业：",g("major")),("姓　　名：",author),
      ("学　　号：",p("student_id")),("指导教师：",p("advisor")),("提交日期：",p("date")))
    align(center,grid(columns:(auto,75mm),column-gutter:6pt,row-gutter:11pt,
      ..rows.map(((k,v))=>(text(k,size:15pt),under(v))).flatten()))
    v(19mm)
  })
  if not anonymous{
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:range(1,calc.max(1,meta.at("statement_pages",default:1))+1))}
    else{leaf({
      v(13mm);cen([东华大学#linebreak()毕业论文（设计）学术诚信声明],n:18pt,font:zh-sans,w:"bold")
      v(20pt)
      [本人郑重声明：所呈交的毕业论文（设计），是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品及成果的内容。本论文（设计）为本人亲自撰写，对所写的内容负责。本人完全意识到本声明的法律结果由本人承担。]
      v(30pt);align(right,[作者签名：　　　　　　　#linebreak()日期：　　　年　　月　　日])
    })}
    if p("authorization_pdf")!=""{oni-embed-pdf-pages(p("authorization_pdf"),pages:range(1,calc.max(1,meta.at("authorization_pages",default:1))+1))}
    else{leaf({
      v(13mm);cen([东华大学#linebreak()毕业论文（设计）版权使用授权书],n:18pt,font:zh-sans,w:"bold")
      v(20pt)
      [本毕业论文（设计）作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权东华大学可以将本毕业论文（设计）的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本毕业论文（设计）。]
      v(12pt)
      align(center,grid(columns:(auto,auto),column-gutter:8pt,
        grid.cell(rowspan:2,align:left+horizon)[本论文属于], [保密□，在　　年解密后适用本授权书。], [不保密□。]))
      cen([（请在以上方框内打“√”）]);v(30pt)
      grid(columns:(1fr,1fr),row-gutter:10pt,[指导教师签名：],[作者签名：],
        [日期：　　　年　　月　　日],[日期：　　　年　　月　　日])
    })}
  }
  if not anonymous and p("task_pdf")!=""{oni-embed-pdf-pages(p("task_pdf"),pages:range(1,calc.max(1,meta.at("task_pages",default:1))+1))}
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-strong,weight:"bold",size:if l==1{16pt}else{14pt})
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{15pt}else{7pt},below:if l==1{15pt}else{6pt},sticky:true,[
      #if l>=3{h(2em)}#it
    ]))
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep,f)=if x.len()>0{
    v(12pt);block({set par(first-line-indent:0pt,justify:false);text(tag,font:f,weight:"bold");x.join(sep)})
  }
  let body=nodes(slots.body)
  set page(..sheet,header:running,header-ascent:6.3mm,footer:folio,footer-descent:4mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    cen(title-cn,n:16pt,font:zh-sans,w:"bold");v(12pt)
    cen([摘　要],n:16pt,font:zh-sans,w:"bold");v(12pt)
    slots.abstract;kw([关键词：],meta.keywords_list,"，",zh-sans);new()
  }
  if "abstract-en" in slots{
    if g("title_en")!=""{cen(upper(g("title_en")),n:16pt,font:latin-serif,w:"bold");v(12pt)}
    cen([ABSTRACT],n:16pt,font:latin-serif,w:"bold");v(12pt)
    slots.at("abstract-en");kw([KEY WORDS: ],meta.keywords_en_list,", ",latin-serif);new()
  }
  if body.any(root){
    cen([目　录],n:16pt,font:zh-sans,w:"bold");v(12pt)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    outline(title:none,depth:3,indent:1em);new()
  }
  counter(page).update(1);[#metadata(none)<dhu-body>]
  if "foreword" in slots{title([前言],slots.foreword)}
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:it.columns,
          table.header(table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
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
        new()
        i+=1;counter(math.equation).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
        if app{
          let h=heading([附录 #numbering("A",i)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
        }else{x}
      }else{
        let j=calc.max(i,1)
        set math.equation(numbering:k=>[（#numbering(if app{"A-1"}else{"1-1"},j,k)）])
        set figure(numbering:k=>numbering(if app{"A-1"}else{"1-1"},j,k));x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();heading(text([参考文献],font:zh-sans,size:18pt,weight:"bold"),numbering:none)
    render-bib(slots.bibliography,size:12pt,leading:3pt,entry-spacing:3pt)
  }
  if "translation" in slots{title([外文原文及译文],slots.translation)}
  if not anonymous and p("grade_pdf")!=""{new();oni-embed-pdf-pages(p("grade_pdf"),pages:range(1,calc.max(1,meta.at("grade_pages",default:1))+1))}
  if "appendix" in slots{
    new()
    let xs=nodes(slots.appendix);let first=xs.position(root)
    if first!=none and first>0{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      xs=(xs.at(first),)+intro+xs.slice(first+1)
    }
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    if not xs.any(root){heading([附录],numbering:none)}
    series(xs,app:true)
  }
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
}
