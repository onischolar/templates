#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let face=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:20mm))
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let abstract-title=meta.title + (if g("subtitle")==""{""}else{"——"+g("subtitle")})
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.at("depth",default:1)==1
  let new()=pagebreak(weak:true)
  let cen(c,n:16pt,f:zh-sans,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:4pt,leading:4pt,justify:false)
    text(c,font:f,size:n,weight:w)
  })
  show: oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  leaf({
    set par(first-line-indent:0pt,spacing:6pt,leading:6pt,justify:false)
    align(center,image("wordmark.png",width:60mm))
    v(22pt);cen([本科毕业论文（设计）],n:26pt,f:zh-serif,w:"bold")
    let field(c,f)=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),cen(c,f:f))
    v(1fr)
    grid(columns:(43mm,1fr),row-gutter:11pt,
      text([论文题目（中文）],size:16pt,weight:"bold"),field(abstract-title,zh-serif),
      text([论文题目（英文）],size:16pt,weight:"bold"),field(g("title_en"),latin-serif))
    v(1fr)
    align(center,grid(columns:(28mm,64mm),row-gutter:11pt,
      ..(("学生姓名",names.join("、")),("指导教师",if blind{""}else{g("advisor")}),
         ("学　　院",if blind{""}else{g("college")}),("专　　业",g("major")),("年　　级",g("grade")))
        .map(((k,v))=>(cen(k,f:zh-serif),field(v,zh-serif))).flatten()))
    v(1fr);cen([兰州大学教务处])
  })
  if not blind and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:range(1,int(meta.at("statement_pages",default:1))+1))}
  else if not blind{leaf({
    cen([诚信责任书],f:zh-serif,w:"bold");v(18pt)
    [本人郑重声明：本人所呈交的毕业论文（设计），是在导师的指导下独立进行研究所取得的成果。毕业论文（设计）中凡引用他人已经发表或未发表的成果、数据、观点等，均已明确注明出处。除文中已经注明引用的内容外，不包含任何其他个人、集体已经发表或未发表的论文。]
    parbreak();[本声明的法律责任由本人承担。]
    v(24pt);[论文作者签名：　　　　　　　　　日　期：]
    v(1fr);cen([关于毕业论文（设计）使用授权的声明],f:zh-serif,w:"bold");v(18pt)
    [本人在导师指导下所完成的论文及相关的职务作品，知识产权归属兰州大学。本人完全了解兰州大学有关保存、使用毕业论文（设计）的规定，同意学校保存或向国家有关部门或机构送交论文的纸质版和电子版，允许论文被查阅和借阅；本人授权兰州大学可以将本毕业论文（设计）的全部或部分内容编入有关数据库进行检索，可以采用任何复制手段保存和汇编本毕业论文（设计）。本人离校后发表、使用毕业论文（设计）或与该毕业论文（设计）直接相关的学术论文或成果时，第一署名单位仍然为兰州大学。]
    parbreak();[本毕业论文（设计）研究内容：]
    parbreak();[　□ 可以公开 \ 
      　□ 不宜公开，已在学位办公室办理保密申请，解密后适用本授权书。 \ 
      （请在以上选项内选择其中一项打“√”）]
    v(21pt);[论文作者签名：　　　　　　　　　导师签名： \ 
             日　　　期：　　　　　　　　　日　　期：]
  })}
  let header=stack(dir:ttb,spacing:2pt,text(font:face,size:9pt,grid(columns:(auto,1fr),
    column-gutter:1em,[兰州大学本科毕业论文（设计）],align(right,{set par(first-line-indent:0pt,leading:2pt,spacing:2pt);meta.title}))),line(length:100%,stroke:.5pt))
  let folio(fmt)=context {
    let loc=here().page()
    let start=query(<ug-appendix-start>).at(0,default:none)
    let end=query(<ug-appendix-end>).at(0,default:none)
    let in-appendix=start!=none and loc>=start.location().page() and (end==none or loc < end.location().page())
    if fmt!="1" or not in-appendix or meta.at("appendix_folio",default:false){
      cen(numbering(fmt,..counter(page).get()),n:10.5pt,f:face)
    }
  }
  let explicit(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let decor(c,top:24pt,bot:18pt,margin:0pt)=block(sticky:true,above:top,below:bot,inset:(left:margin),c)
  let chapter-label(..ns)={
    let p=ns.pos()
    if p.len()==1{[第#numbering("一",p.first())章]}else{numbering("1.1",..p.slice(1))}
  }

  set heading(numbering:chapter-label)
  show heading:it=>{
    let l=it.level
    let spaced=if l==1 and it.numbering!=none{[#context counter(heading).display(it.numbering)　#it.body]}else{it}
    set text(font:zh-sans,weight:if l==1{"bold"}else{"regular"},size:(16pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,spacing:4pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},decor(spaced,top:if l>=3{12pt}else{24pt},
      bot:if l==1{18pt}else{6pt},margin:if l>=3{24pt}else{0pt}))
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(20pt)
    block({set par(first-line-indent:0pt);strong([#tag#x.join(sep)])})
  }
  set page(..sheet,header:none,footer:folio("I"),footer-descent:14.3mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    v(24pt);cen(abstract-title,n:22pt,f:zh-serif,w:"bold");v(18pt)
    cen([中文摘要]);v(8pt);slots.abstract;kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots{
    new();v(24pt);cen(g("title_en"),n:22pt,f:latin-serif);v(18pt)
    cen([Abstract],f:latin-sans,w:"bold");v(8pt)
    set text(lang:"en",font:latin-serif)
    set par(first-line-indent:(amount:2em,all:true))
    slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")
  }
  set page(..sheet,header:none,footer:none,numbering:none)
  if "preface" in slots{explicit([前　言],slots.preface,listed:false)}
  let body=nodes(slots.body)
  if body.any(root) or "introduction" in slots or "conclusion" in slots{
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:if it.level>=3{12pt}else{14pt},weight:if it.level==1 and it.element.func()==heading{"bold"}else{"regular"})
      #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context counter(page).at(it.element.location()).first()
    ]))
    explicit([目　录],outline(title:none,depth:3,indent:1em),listed:false)
    context {
      let pics=figure.where(kind:image)
      let tabs=figure.where(kind:table)
      if query(pics).len()>0{explicit([图目录],outline(title:none,target:pics),listed:false)}
      if query(tabs).len()>0{explicit([表目录],outline(title:none,target:tabs),listed:false)}
    }
  }
  set page(..sheet,header:header,header-ascent:6.5mm,footer:folio("1"),footer-descent:14.3mm,numbering:none)
  counter(page).update(1);counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):f=>{show figure.caption:set block(above:6pt,below:12pt);f}
  show figure.where(kind:table):f=>{show figure.caption:set block(above:6pt,below:6pt);f}
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=it.columns.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page(){
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,f:face)
        })
        table(columns:it.columns,align:it.align,table.header(repeat,table.hline(stroke:1.5pt),..h.children,
          table.hline(stroke:.75pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(supplement:[式],numbering:k=>[（#k）],number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  let reset-illustrations()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
  }
  if "introduction" in slots{let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled{new();for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }}else{explicit([绪　论],intro-content)}}
  let ch=0
  for x in body{
    if root(x){
      new()
      let tag=x.at("label",default:none)
      let intro=x.body in ([绪论],[引言],[序言])
      let conclusion=x.body in ([结论],[结语])
      if intro or conclusion{
        let h=heading(if intro{[绪　论]}else{[结　论]},numbering:none)
        if tag==none{h}else{[#h#tag]}
      }else{reset-illustrations();ch+=1;x}
    }else{set figure(numbering:k=>numbering("1.1",calc.max(1,ch),k));x}
  }
  if "conclusion" in slots{explicit([结　论],slots.conclusion)}
  let bib(c)=render-bib(c,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)
  if slots.bibliography!=none and slots.bibliography!=[]{explicit([参考文献],bib(slots.bibliography))}
  if "appendix" in slots or "appendix-references" in slots or "further-reading" in slots{
    new();[#metadata(none)<ug-appendix-start>]
    reset-illustrations();counter(math.equation).update(0)
    set figure(numbering:"1")
    set text(size:10.5pt);set par(leading:9.5pt,spacing:9.5pt)
    explicit([附　　录],{
      for c in nodes(slots.at("appendix",default:[])){
        if c.func()==heading{{
          let fields=c.fields()
          let tag=fields.remove("label",default:none)
          let old-depth=fields.remove("depth",default:none)
          fields.insert("level",calc.min(c.depth+1,4))
          fields.insert("numbering",none)
          let body=fields.remove("body")
          let hd=heading(..fields,body)
          if tag!=none{[#hd#tag]}else{hd}
        }}
        else{c}
      }
      if "appendix-references" in slots{heading([附录参考文献],level:2,numbering:none);slots.at("appendix-references")}
      if "further-reading" in slots{heading([参考书目],level:2,numbering:none);bib(slots.at("further-reading"))}
    })
  }
  if "index" in slots or (not blind and "acknowledgements" in slots){
    new();[#metadata(none)<ug-appendix-end>]
  }
  if "index" in slots{explicit([索　引],slots.index)}
  if not blind and "acknowledgements" in slots{
    explicit([致　　谢],text(font:zh-fangsong,slots.acknowledgements))
  }
}
