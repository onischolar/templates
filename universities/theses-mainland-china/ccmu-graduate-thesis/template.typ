#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let phd=g("doctoral")==true
  let prof=g("professional")==true
  let eq=g("equivalent")==true
  let school="首都医科大学"
  let kind=(if phd{"博士"}else{"硕士"})+"学位论文"
  let face=latin-serif+zh-serif
  let sans=latin-sans+zh-sans
  let sheet=(paper:"a4",margin:(x:32mm,y:38mm))
  let cover-sheet=(paper:"a4",margin:(x:21mm,y:24mm))
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let cen(c,n:16pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#c],font:font,size:n,weight:w)
  })
  let folio=context cen(counter(page).display("1"),n:10.5pt,font:latin-serif)
  let leaf(c)=page(..cover-sheet,numbering:none,header:none,footer:none,c)
  let fields(rows,n:14pt,f:face,gap:7pt,label-width:7)={
    set text(font:f,size:n)
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    grid(columns:(label-width*n,1fr),row-gutter:gap,column-gutter:3pt,
      ..rows.map(((a,b))=>([#a：],[#b])).flatten())
  }
  set footnote(numbering:i=>context {
    let previous=query(footnote)
    let fn=previous.at(i - 1,default:none)
    let n=if fn!=none{previous.slice(0,i).filter(x=>x.location().page()==fn.location().page()).len()}else{1}
    str(n)
  })
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
  let top-metadata()={
    if eq{text([同等学力申请#kind],size:12pt,font:sans,weight:"bold");v(8pt)}
    grid(columns:(1fr,1fr),row-gutter:12pt,
      [单位代码：10025],[分类号：#g("class_code")],[学　　号：#private("student_id")],[密　级：#g("access")])
  }
  let front(outer:false)={
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    if not blind{top-metadata()}
    v(if blind{1.2fr}else{.85fr})
    align(center,image(if outer and not blind{"ccmu-logo-print.png"}else{"ccmu-logo.png"},width:72mm))
    v(15pt);cen(kind,n:40pt,font:sans)
    if blind{v(10pt);cen([（双盲评阅专用）],n:12pt,font:sans,w:"bold")}
    v(1.2fr)
    if blind{
      fields((("论文题目",underline(meta.title)),("学科专业",g("major")),("学位类型（学术或专业）",if prof{"专业"}else{"学术"}),
        ("论文编号",g("thesis_number"))),n:12pt,gap:10pt,label-width:11)
    }else{
      cen(meta.title,n:14pt,font:sans,w:"bold");v(9pt)
      cen(g("title_en"),n:14pt,font:latin-serif,w:"bold");v(1.35fr)
      let rows=((if eq{"申请人"}else{"研究生"},names.join("、")),("学科专业",g("major")),("指导教师",private("advisor")),
        ..(if phd and private("coadvisor")!=""{(("副导师",private("coadvisor")),)}else{()}),
        ("导师单位",private("institution")),("完成日期",private("date")))
      fields(rows,n:14pt)
    }
    v(.4fr)
  }
  if not blind and g("wrap_cover")==true{
    let units=school.len()+kind.len()+meta.title.len()+g("major").len()+names.join("、").len()+12
    let spine-size=calc.min(11,700 / units)*1pt
    page(width:430mm,height:297mm,margin:0pt,header:none,footer:none,numbering:none,{
      grid(columns:(210mm,10mm,210mm),rows:(297mm,),
        [],block(width:10mm,height:297mm,stroke:(left:.3pt,right:.3pt),{
          align(center+horizon,rotate(90deg,block(width:263mm,[
            #text(school+kind,size:spine-size) #h(1fr)
            #text(meta.title,size:spine-size,weight:"bold") #h(1fr)
            #text(g("major"),size:spine-size)　#text(names.join("、"),size:spine-size)　#text([#g("spine_year")],size:spine-size)
          ])))
        }),
        block(width:210mm,height:297mm,inset:(x:21mm,y:24mm),front(outer:true)))
    })
  }else{leaf(front(outer:true))}
  if not blind{
    leaf(front())
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen(school,font:sans,n:16pt);v(8pt);cen([学位论文原创性声明],font:sans,n:16pt,w:"bold");v(15pt)
      [本人郑重声明：所呈交的论文是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果作品。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果由本人承担。]
      v(14pt);[作者签名：　　　　　　　日期：　　　年　月　日]
      v(6pt);[导师签名：　　　　　　　日期：　　　年　月　日]
      v(24pt);cen([学位论文版权使用授权书],font:sans,n:16pt,w:"bold");v(15pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权首都医科大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
      v(6pt);par([本学位论文属于（请在以下相应方框内打“√”）：])
      par([1．延时公开□，在　　年　月　日解密后适用本授权书。#linebreak()2．公开□。])
      v(12pt);[作者签名：　　　　　　　日期：　　　年　月　日]
      v(6pt);[导师签名：　　　　　　　日期：　　　年　月　日]
    })}
    if g("revision_pdf")!=""{oni-embed-pdf-pages(g("revision_pdf"),pages:(1,))}
    if "revision-declaration" in slots and g("revision_pdf")==""{leaf(slots.at("revision-declaration"))}
  }
  set heading(numbering:"1.1")
  show heading: it=>{
    set text(font:sans,size:16pt,weight:"bold")
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if it.level==1{center}else{left},block(above:12pt,below:9pt,sticky:true,inset:(left:if it.numbering==none and it.level>2{(it.level - 2)*1em}else{0pt}),it))
  }
  let sec(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(t,x,sep)=if x.len()>0{v(9pt);block({set par(first-line-indent:0pt);[#strong(t)#x.join(sep)]})}
  let body=nodes(slots.body)
  set page(..sheet,header:none,footer:none,numbering:none)
  if body.any(root) or "abstract" in slots or "abstract-en" in slots{
    sec([目　录],outline(title:none,depth:3,indent:2em),listed:false)
  }
  new()
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set page(..sheet,header:cen(school+kind,n:9pt),header-ascent:6.5mm,footer:folio,footer-descent:8.7mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{sec([中文摘要],{slots.abstract;kw([关键词：],meta.keywords_list,"，")})}
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en",size:12pt)
    show heading:it=>cen(it,n:16pt,font:latin-serif,w:"bold")
    new()
    if g("title_en")!=""{cen(g("title_en"),n:16pt,font:latin-serif,w:"bold");v(10pt)}
    heading([英文摘要],numbering:none)
    slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,", ")
  }
  if "introduction" in slots{let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled{new();for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }}else{sec([前　言],intro-content)}}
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
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt)
        })})
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let chapter-n=0
  let intro=false
  for x in body{
    if root(x){
      if x.body==[前言] or x.body==[绪论] or x.body==[引言]{
        intro=true;new()
        let h=heading([前　言],numbering:none)
        let l=x.at("label",default:none)
        if l==none{h}else{[#h#l]}
      }else{
        intro=false;chapter-n+=1
        if g("chapter_numbers")==true{reset()}
        x
      }
    }else{
      set heading(numbering:none) if intro
      let k=calc.max(chapter-n,1)
      set figure(numbering:if g("chapter_numbers")==true{i=>numbering("1.1",k,i)}else{"1"})
      set math.equation(numbering:if g("chapter_numbers")==true{i=>[(#numbering("1.1",k,i))]}else{"(1)"})
      x
    }
  }
  if "literature-review" in slots{sec([文献综述],slots.at("literature-review"))}
  if slots.bibliography!=none and slots.bibliography!=[]{
    sec([参考文献],render-bib(slots.bibliography,size:12pt,entry-spacing:0pt,leading:6pt))
  }
  if "appendix" in slots{
    sec([附　录],{
      set heading(numbering:none,outlined:false)
      slots.appendix
    })
  }
  if not blind and "committee-resolution" in slots{
    sec([学位论文答辩委员会组成和答辩决议],slots.at("committee-resolution"))
  }
  if "publications" in slots or "achievements-blind" in slots{
    sec([攻读学位期间获得学术成果情况],if blind{slots.at("achievements-blind",default:[])}else{slots.publications})
  }
  if not blind and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
  if not blind and (phd or not prof) and "biography" in slots{sec([个人简历],slots.biography)}
}
