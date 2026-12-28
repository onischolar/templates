#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25.4mm,bottom:25.4mm,left:27mm,right:20mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0, -2) + zh-sans
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)={
    let a=xs.pos()
    if a.len()==1{[第#a.first()章#h(1em)]}else{[#numbering("1.1",..a)#h(1em)]}
  }
  let split-caption(c)={
    let before=[];let after=none
    for x in (if c.func()==[].func(){c.children}else{(c,)}){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let back()=leaf(box(width:0pt,height:0pt))
  let blank(loc)=query(<cpu-end>).any(x=>x.location().page()==loc.page()-1) and query(<cpu-start>).any(x=>x.location().page()==loc.page()+1)
  let fmt(loc)="1"
  let folio=context if not blank(here()){cen(counter(page).display(fmt(here())),n:10.5pt,font:latin-serif)}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:13pt,spacing:0pt,justify:true)
  if not anonymous and g("signed_cover_pdf")!=""{oni-embed-pdf-pages(g("signed_cover_pdf"),pages:(1,))}
  else{leaf({
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    if not anonymous{
      align(right,block(width:67mm,height:21mm,stroke:.5pt,inset:3pt,[指导教师#linebreak()签 名 栏]))
    }else{v(21mm)}
    v(12mm)
    if not anonymous{cen([中国药科大学],n:24pt,font:zh-sans,w:"bold")}else{v(24pt)}
    v(13pt);cen([本　科　毕　业　论　文],n:24pt,font:zh-sans,w:"bold")
    v(1fr)
    let fields=(("中文题目",meta.title),("英文题目",g("title_en")),("学　院",p("department")),
      ("专　业",p("major")),("学　号",p("student_id")),("姓　名",author),("指导教师",p("advisor")),
      ([课　题#linebreak()完成场所],p("site")))
    align(center,block(width:88%,grid(columns:(7em,1fr),row-gutter:5pt,align:left+horizon,
      ..fields.map(((k,v))=>(block(width:100%,stroke:.45pt,inset:5pt,[#k]),
        block(width:100%,stroke:.45pt,inset:5pt,[#v]))).flatten())))
    v(1fr);cen([论文工作时间：#g("started") 至 #g("date")],n:14pt)
  })}
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(19mm);cen([承 诺 书],n:18pt,font:zh-sans,w:"bold");v(28pt)
      [本人所呈交的纸质版毕业论文（设计）是个人在导师的指导下进行研究工作所取得的原创性研究成果，且与上传至学校毕业设计（论文）智能管理系统中的电子版终稿完全一致。]
      parbreak();[除参考文献中所列出的内容外，本论文（设计）不包含其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，也已在文中明确说明并表示谢意。]
      parbreak();[在此，本人郑重承诺：如经核查，发现本人存在剽窃他人研究成果等学术不端行为，本人愿承担责任，并接受学校或相关部门关于学历、学位等方面的处理，且不受时间的限制。]
      v(35pt);cen([作者签名：　　　　　　　　　],n:14pt);v(14pt);cen([日期：　　　　　　　　　],n:14pt)
    })}
  }
  set heading(numbering:chapter,supplement:[章])
  show heading: it=>{
    let l=it.level
    set text(font:if l>=3{face}else{sans},weight:"bold",size:(16pt,14pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(inset:(left:if l>=4{2em}else{0pt}),above:if l==1{14pt}else{8pt},below:if l==1{12pt}else{6pt},sticky:true,it))
  }
  let year=g("year")
  let track=if anonymous{[#if year!=""{[#year 届]}本科毕业论文（设计）]}
    else{[中国药科大学#if year!=""{[ #year 届]}本科毕业论文（设计）]}
  let header=context if not blank(here()){block(width:100%,cen(track,n:10.5pt))}
  let next()=pagebreak(weak:true)
  let title(t,c,listed:true)={
    next();heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(16pt)
    block({set par(first-line-indent:0pt);text([#tag],font:sans,weight:"bold");x.join(sep)})
  }
  set par(first-line-indent:(amount:2em,all:true),leading:13pt,spacing:13pt,justify:true)
  let body=nodes(slots.body)
  set page(..sheet,header:header,header-ascent:12mm,footer:folio,footer-descent:6.08mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots or "abstract-en" in slots or body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#box(width:1fr,it.fill)
      #context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    title([目录],outline(title:none,depth:3,indent:1em),listed:false)
    if "abstract" in slots{
      show heading.where(numbering:none):it=>cen(it.body,n:16pt,font:sans,w:"bold")
      title([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})
    }
    if "abstract-en" in slots{
      show heading.where(numbering:none):it=>cen(it.body,n:16pt,font:latin-serif,w:"bold")
      set text(font:latin-serif,lang:"en")
      title([ABSTRACT],{slots.at("abstract-en");kw([Key words: ],meta.keywords_en_list,"; ")})
    }
    if "symbols" in slots{title([缩略语],slots.symbols)}
  }
  next()
  [#metadata(none)<cpu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:sans,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,font:face)
        })})
        table(columns:(1fr,)*n,
          table.header(repeat,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:1pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        next();reset()
        let intro=false
        if not intro{n+=1}
        if appendix{
          counter(heading).update(n - 1)
          let h=if x.body in ([],[ ]){heading([附录 #numbering("A",n)],numbering:none)}else{heading(x.body,numbering:n=>[附录 #numbering("A",n)],supplement:[节])}
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else if intro{
          let h=heading(x.body,numbering:none)
          let tag=x.at("label",default:none);if tag==none{h}else{[#h#tag]}
        }else{x}

      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if n==0{none}else if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>if n==0{numbering("1",k)}else{numbering(if appendix{"A-1"}else{"1-1"},i,k)})
        show figure.where(kind:image):set figure(supplement:if appendix{[附图]}else{[图]})
        show figure.where(kind:table):set figure(supplement:if appendix{[附表]}else{[表]})
        set math.equation(numbering:k=>if n==0{[（#k）]}else{[（#numbering(if appendix{"A-1"}else{"1-1"},i,k)）]})
        x
      }
    }
  }

  if "preface" in slots{title([前言],slots.at("preface"))}
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:12pt,leading:13pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let k=xs.position(root)
    if k==none{series((heading(depth:1,[]),)+xs,appendix:true)}
    else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      let adjusted=xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1)
      series(adjusted,appendix:true)
    }
  }
  
  if "additional-figures" in slots{title([附图],slots.at("additional-figures"))}
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
}
