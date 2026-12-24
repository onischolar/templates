#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25mm,bottom:20mm,inside:25mm,outside:20mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..xs)=if xs.pos().len()==1{[第#xs.pos().first()章]}else{numbering("1.1",..xs.pos())}
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#c],size:n,font:f,weight:w)
  })
  let leaf(c,m:margin)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let bd=g("baoding")==true
  leaf({
    align(center,image("wordmark.png",height:if bd{18mm}else{26mm}))
    v(13mm)
    cen([毕 业 设 计（论 文）],n:if bd{37pt}else{45pt},f:if bd{face}else{zh-kai},w:"bold")
    v(1fr)
    let fields=(("论文题目：",meta.title),("院　系：",p("department")),("专　业：",g("major")),
      ("班　级：",p("class_name")),("姓　名：",names.join("、")),("学　号：",p("student_id")),("指导教师：",p("advisor")))
    let form=fields
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    align(center,block(width:153mm,grid(columns:(35mm,1fr),column-gutter:5pt,row-gutter:12pt,align:left+top,
      ..form.map(((k,b))=>(text(k,font:if bd{face}else{zh-kai},size:if bd{17pt}else{20pt}),block(width:100%,inset:(bottom:3pt),stroke:(bottom:.45pt),text([#b],size:if bd{17pt}else{20pt})))).flatten())))
    v(1.3fr);cen(g("date"),n:if bd{18pt}else{24pt},f:if bd{face}else{zh-kai},w:"bold")
  })
  if not anonymous{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else if "declaration" in slots{leaf({cen([独创性声明],n:18pt,f:zh-sans,w:"bold");v(14pt);slots.declaration})}
    else{leaf({
      set text(size:14pt,font:face)
      set par(leading:14pt,first-line-indent:(amount:2em,all:true))
      let signature=box(width:41mm,baseline:0pt,stroke:(bottom:.4pt))[]
      cen([独创性声明],n:18pt,f:zh-sans,w:"bold");v(14pt)
      [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得华北电力大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
      v(14pt);align(left,[作者签名：#signature　　日期：　　年　　月　　日]);v(14pt)
      cen([论文使用授权],n:18pt,f:zh-sans,w:"bold");v(14pt)
      [本学位论文作者完全了解华北电力大学有关保留、使用学位论文的规定，有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许论文被查阅和借阅。本人授权华北电力大学可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。]
      parbreak();[（保密的学位论文在解密后应遵守此规定）]
      v(14pt);align(left,[作者签名：#signature　　导师签名：#signature])
      align(right,[日期：　　年　　月　　日])
    })}
  }
  let in-body(loc)={
    let m=query(<ncepu-ug-body>).at(0,default:none)
    m!=none and loc.page()>=m.location().page()
  }
  let pg(loc)=numbering(if in-body(loc){"1"}else{"I"},..counter(page).at(loc))
  let header=stack(dir:ttb,spacing:2pt,block(width:100%,cen([华北电力大学本科毕业设计（论文）],n:10.5pt)),
    line(length:100%,stroke:.7pt))
  set page(..sheet,header-ascent:9mm,footer-descent:5mm,header:none,
    footer:context if not query(<ncepu-ug-unpaged>).any(x=>x.location().page()==here().page()){cen(pg(here()),n:9pt)},numbering:none)
  set heading(numbering:chapter)
  show heading: it=>{
    let n=it.level
    set text(font:latin-serif.slice(0, -2) + zh-sans,weight:"bold",size:(18pt,15pt,14pt,12pt).at(n - 1,default:12pt))
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(if n==1{center}else{left},block(above:(0pt,18pt,12pt,12pt).at(n - 1,default:12pt),below:if n==1{18pt}else{6pt},sticky:true,it))
  }
  let body=nodes(slots.body)
  counter(page).update(1)
  let kw(t,k,sep)=if k.len()>0{
    v(10pt);block({set par(first-line-indent:0pt);text(t,font:latin-serif.slice(0, -2) + zh-sans,weight:"bold",size:14pt);k.join(sep)})
  }
  if "abstract" in slots{title([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"，")})}
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    title([ABSTRACT],{slots.at("abstract-en");kw([KEY WORDS: ],meta.keywords_en_list,", ")})
  }
  if body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context pg(it.element.location())
    ]))
    new();[#metadata(none)<ncepu-ug-unpaged>]
    heading([目　录],numbering:none,outlined:false);outline(title:none,depth:3,indent:1em)
    if g("catalogs")==true{
      title([图目录],outline(title:none,target:figure.where(kind:image)),listed:false)
      title([表目录],outline(title:none,target:figure.where(kind:table)),listed:false)
    }
  }
  if "symbols" in slots{title([缩略词表],slots.symbols)}
  new();set page(header:header)
  counter(page).update(1);[#metadata(none)<ncepu-ug-body>];counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Table"}else{"Figure"}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,f:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,f:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans)
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续表）],n:10.5pt)
        })})
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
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
        if n>0 or appendix{new()};reset();n+=1
        if appendix{
          [#metadata(n)<ncepu-ug-app>]
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"a-1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[（#numbering(f,i,k)）])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],[#(slots.at("bib_manual", default: none))#oni-bib-default(entries:slots.bib_entries,leading:7pt,entry-spacing:0pt)])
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
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  let translated(c,t,eng:false)={
    reset()
    counter(heading).update(0)
    set heading(numbering:"1")
    set math.equation(numbering:"(1)")
    set figure(numbering:"1")
    if eng{
      show figure.where(kind:image):set figure(supplement:[Figure])
      show figure.where(kind:table):set figure(supplement:[Table])
      title(t,c)
    }else{title(t,c)}
  }
  if "translation-zh" in slots{
    new();counter(page).update(1)
    translated(slots.at("translation-zh"),if g("translation_cn_title")==""{[外文资料译文]}else{g("translation_cn_title")})
  }
  if "translation-original" in slots{
    translated(slots.at("translation-original"),if g("translation_original_title")==""{[外文资料原文]}else{g("translation_original_title")},eng:true)
  }
}
