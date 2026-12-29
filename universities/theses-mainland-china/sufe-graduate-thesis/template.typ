#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(x=>x.name)}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0, -2) + zh-sans
  let paper=(paper:"a4",margin:(top:38mm,bottom:38mm,left:32mm,right:32mm))
  let leaf(c)=page(..paper,header:none,footer:none,numbering:none,c)
  let duplex=g("print_duplex")==true
  let cover=g("cover_paper")==true
  let degree=g("degree")
  let endnotes=g("chapter_endnotes")==true
  let blank()=leaf(box(height:1pt))
  let odd()=context if calc.rem(here().page(),2)==0{
    [#metadata(none)<sufe-blank>];box(height:1pt)
    pagebreak()
    counter(page).update(n=>n - 1)
  }
  let cen(c,n:16pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    text([#c],size:n,font:f,weight:w)
  })
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let sec(..x)={
    let a=x.pos();let i=a.last()
    if a.len()==1{[第#numbering("一",i)章　　]}
    else if a.len()==2{[第#numbering("一",i)节　　]}
    else if a.len()==3{[#numbering("一",i)、]}
    else if a.len()==4{[（#numbering("一",i)）]}
    else if a.len()==5{[#i、]}else{[（#i）]}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  leaf({
    align(right,block(width:65mm,{
      set par(first-line-indent:0pt,leading:6pt)
      text([学校代码：10272],font:face,size:10.5pt,weight:"bold")
      if g("secrecy")!=""{parbreak();text([密　　级：#g("secrecy")],font:face,size:10.5pt,weight:"bold")}
      if not blind and p("student_id")!=""{parbreak();text([学号或学员号：#p("student_id")],font:face,size:10.5pt,weight:"bold")}
    }))
    v(1fr);cen(meta.title,n:22pt,f:face)
    v(.8fr)
    let rows=(("培养院（系、所）",p("college")),("一级学科名称",g("primary_subject")),("二级学科名称",g("secondary_subject")),("学位论文类别",degree),("论文作者",ns.join("、")),("指导教师",p("advisor")))
    align(center,block(width:100%,grid(columns:(50mm,1fr),row-gutter:10pt,align:left+horizon,
      ..rows.map(((k,v))=>(text(k,font:face,size:16pt,weight:"bold"),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),
        cen(v,n:16pt,f:face)))).flatten())))
    v(.7fr);cen([上海财经大学],n:16pt,f:face);v(12pt);cen(g("finish_date"),n:14pt,f:face,w:"regular")
  })
  if duplex{blank()}
  if not blind{
    if p("statement_pdf")!=""{
      oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))
      if duplex{blank()}
    }else{
      if "declaration" in slots{leaf(slots.declaration)}
      else{leaf({
        set text(font:zh-fangsong,size:14pt)
        set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
        cen([学位论文（实践成果）原创性声明],n:16pt,f:zh-fangsong);v(12pt)
        [本人郑重声明：所呈交的学位论文（实践成果），是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文（实践成果）不含任何其他个人或集体已经发表或撰写过的作品成果。对本人的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全知晓本声明的法律结果由本人承担。]
        v(14mm);[论文作者签名：　　　　　　　　　日期：　　　年　　月　　日]
        v(24mm);cen([学位论文（实践成果）版权使用授权书],n:16pt,f:zh-fangsong);v(12pt)
        [本人完全了解上海财经大学关于收集、保存、使用学位论文（实践成果）的规定，即：按照有关要求提交学位论文（实践成果）的印刷本和电子版本。上海财经大学有权保留并向国家有关部门或机构送交本论文（实践成果）的复印件和扫描件，允许论文（实践成果）被查阅和借阅。本人授权上海财经大学可以将学位论文（实践成果）的全部或部分内容编入有关数据库进行检索和传播，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文（实践成果）。]
        v(14mm)
        grid(columns:(1fr,1fr),[论文作者签名：],[导师签名：],[日期：　　　年　　月　　日],[日期：　　　年　　月　　日])
      })}
      if duplex{blank()}
    }
  }
  let chaptered=nodes(slots.body).any(root)
  let marked(l,loc)=query(l).any(x=>x.location().page()<=loc.page())
  let isblank(loc)=query(<sufe-blank>).any(x=>x.location().page()==loc.page())
  let fmt(loc)=numbering(if marked(<sufe-body>,loc){"1"}else{"I"},..counter(page).at(loc))
  let folio=context if marked(<sufe-body>,here()) and not isblank(here()){cen(fmt(here()),n:10.5pt,f:face,w:"regular")}
  let hdr=context if not isblank(here()){
    let hs=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page())
    let h=hs.at(-1,default:none)
    if h!=none{
      let t=if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#h.body]}
      cen(t,n:10.5pt,f:if h.body==[Abstract]{latin-serif}else{face},w:"regular")
    }
  }
  set page(..paper,header:hdr,header-ascent:8mm,footer:folio,footer-descent:10mm,numbering:none)
  counter(page).update(1)
  set heading(numbering:sec)
  show heading:it=>{
    let l=it.level
    let s=(16pt,14pt,13pt,12pt).at(l - 1,default:10.5pt)
    set text(font:if it.body==[Abstract]{latin-sans}else{sans},size:s,weight:"bold")
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    align(if l<=2{center}else{left},block(inset:(left:if l>=3{2em}else{0pt}),sticky:true,above:if l<=2{24pt}else{12pt},below:if l==1{18pt}else{6pt},it))
  }
  let section(t,c,break-page:true)={if break-page{new()};heading(t,numbering:none);c}
  let kw(t,x,sep,f:face,n:14pt)=if x.len()>0{
    v(n);block({set par(first-line-indent:0pt)
    set text(font:f,size:n);text(t,font:if f==latin-sans{latin-sans}else{sans},weight:"bold");x.join(sep)})
  }
  let first=true
  if "abstract" in slots{
    heading([摘要],numbering:none,outlined:false)
    slots.abstract
    kw([关键词：],meta.keywords_list,"　　",n:12pt)
    first=false
  }
  if "abstract-en" in slots{
    if not first{new()}
    heading([Abstract],numbering:none,outlined:false)
    {set text(font:latin-serif,size:12pt,lang:"en");slots.at("abstract-en")}
    kw([Key Words: ],meta.keywords_en_list,"  ",n:12pt)
    first=false
  }
  show outline.entry:it=>link(it.element.location(),it.indented(
    it.prefix(),[
    #it.body() #box(width:1fr,it.fill) #context if marked(<sufe-body>,it.element.location()){fmt(it.element.location())}
  ]))
  if "symbols" in slots{
    if not first{new()}
    heading([符号说明],numbering:none);text(size:10.5pt,slots.symbols);first=false
  }
  if chaptered{
    if not first{new()}
    heading([目录],numbering:none,outlined:false)
    {set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
    outline(title:none,depth:3,indent:1em)}
    first=false
  }
  if not first{new()}
  if duplex{odd()}
  counter(page).update(1);counter(heading).update(0);[#metadata(none)<sufe-body>]
  set figure.caption(separator:h(2em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,f:face,w:"regular"))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1pt),..h.children.map(x=>strong(x)),
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:5pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(size:9pt,font:face)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let nt=counter("sufe-general-endnotes")
  let scope=state("sufe-general-note-scope",1)
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt) if endnotes
  show footnote.entry:n=>if endnotes{[]}else{n}
  show footnote:n=>if not endnotes{n}else{
    nt.step()
    context{
      let i=nt.get().first()
      let j=scope.get()
      [#metadata((j,i,n.body))<sufe-thesis-endnotes>]
      link(label("sufe-endnote-"+str(j)+"-"+str(i)),super([#i]))
    }
  }
  let chapter-notes(j)=if endnotes{context{
    let ns=query(<sufe-thesis-endnotes>).filter(n=>n.value.first()==j)
    if ns.len()>0{
      heading([注释],numbering:none,outlined:false,level:3)
      for q in ns{
        let (_,i,b)=q.value
        [#metadata(i)#label("sufe-endnote-"+str(j)+"-"+str(i))]
        block({set par(first-line-indent:0pt);link(q.location(),[#i.]);h(1em);b})
      }
    }
  }}
  let series(xs,ap:false)={
    let j=0
    if ap and not xs.any(root){new();heading([附录 A],numbering:none);j=1;scope.update(-1);nt.update(0)}
    let first=if ap{xs.position(root)}else{none}
    for (idx,x) in xs.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        if j>0{chapter-notes(if ap{-j}else{j})}
        new()
        j+=1
        scope.update(if ap{-j}else{j})
        nt.update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        if ap{
          let prefix=if idx==first{xs.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          let h=heading([附录 #numbering("A",j)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          {set figure(numbering:i=>numbering("A1",j,i));set math.equation(numbering:i=>[(#numbering("A1",j,i))]);prefix.join()}
        }else{x}
      }else{
        let k=calc.max(j,1)
        set figure(numbering:i=>numbering(if ap{"A1"}else{"1.1"},k,i))
        set math.equation(numbering:i=>[(#numbering(if ap{"A1"}else{"1.1"},k,i))])
        x
      }
    }
    chapter-notes(if ap{-calc.max(j,1)}else{calc.max(j,1)})
  }
  series(nodes(slots.body))
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:9pt,entry-spacing:8pt))
  }
  if "appendix" in slots{series(nodes(slots.appendix),ap:true)}
  if not blind{
    if "acknowledgements" in slots{section([致谢],text(font:zh-fangsong,slots.acknowledgements))}
    if "biography" in slots{section([个人简历],text(size:10.5pt,slots.biography))}
    if "publications" in slots{section([在学期间发表的研究成果],text(size:10.5pt,slots.publications))}
    else if "anonymous-publications" in slots{section([在学期间发表的研究成果],text(size:10.5pt,slots.at("anonymous-publications")))}
  }else if "anonymous-publications" in slots{section([在学期间发表的研究成果],text(size:10.5pt,slots.at("anonymous-publications")))}
  if cover and not blind{
    leaf({v(1fr);cen([上海财经大学　上海市国定路 777 号],n:12pt,f:face,w:"regular");v(10mm)})
    page(paper:"a4",margin:(top:50mm,bottom:50mm,x:25mm),header:none,footer:none,numbering:none,{
      let spin(v)=rotate(90deg,reflow:true,text([#v],font:zh-fangsong,size:14pt))
      let pieces(v,n)={
        let a=v.clusters()
        range(0,a.len(),step:n).map(i=>spin(a.slice(i,calc.min(i+n,a.len())).join("")))
      }
      let ttl=pieces(meta.title,22)
      let names=pieces(ns.join("、"),8)
      align(center,grid(rows:(116mm,43mm,38mm),align:(center+top,center+horizon,center+bottom),
        stack(dir:ltr,spacing:2pt,spin(degree),..ttl),
        stack(dir:ltr,spacing:2pt,..names),
        spin([上海财经大学])))
    })
  }
}
