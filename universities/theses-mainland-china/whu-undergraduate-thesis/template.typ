#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.first(default:"")
  let sheet=(paper:"a4",margin:(top:27.5mm,bottom:25.4mm,left:31.75mm,right:29.5mm))
  let front=(paper:"a4",margin:(top:28mm,bottom:25.4mm,left:25.5mm,right:25.5mm))
  let cover(body)=page(..front,header:none,footer:none,numbering:none,body)
  let next()=pagebreak(weak:true)
  let center-head(body,size:18pt,font:zh-sans,bold:true)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    text(body,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let note-num(n)=context{
    let all=query(footnote)
    let anchor=all.find(f=>counter(footnote).at(f.location()).first()==n)
    let p=if anchor==none{here().page()}else{anchor.location().page()}
    let same=all.filter(f=>f.location().page()==p)
    let i=same.position(f=>counter(footnote).at(f.location()).first()==n)
    numbering("①",if i==none{n}else{i+1})
  }
  let continuation=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      align(right,block(width:100%,{
        set par(first-line-indent:0pt,justify:false)
        text([（续表 #numbering(f.numbering,..f.counter.at(f.location()))）],font:zh-serif,size:10.5pt)
        v(6pt)
      }))
    }
  }}
  show:oni-academic-defaults.with(continued:continuation)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,p.note))}
    p.footnotes
  })
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11.4pt,spacing:11.4pt,justify:true)
  set footnote(numbering:note-num)
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
  set document(title:meta.title,author:if name==""{()}else{(name,)})
  cover({
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    v(22mm)
    align(center,image("assets/whu-wordmark.jpg",width:55mm,alt:"武汉大学"))
    v(10mm)
    center-head([本科毕业论文（设计）],size:22pt,font:zh-serif)
    v(28mm)
    center-head(meta.title,size:26pt,font:zh-kai,bold:false)
    v(1fr)
    if not meta.is_blind{
      let rows=(
        ([姓　　名：],name),
        ([学　　号：],g("student_id")),
        ([专　　业：],g("major")),
        ([学　　院：],g("department")),
        ([指导教师：],g("supervisor"))
      )
      set text(font:zh-serif,size:14pt)
      align(center,block(width:112mm,grid(columns:(39mm,1fr),column-gutter:3mm,row-gutter:14pt,align:(left+top,center+top),..rows.map(((a,b))=>(a,b)).flatten())))
      v(29mm)
      center-head(g("date"),font:zh-serif,size:14pt,bold:false)
      v(8mm)
    }
  })
  if not meta.is_blind and (name!="" or has("declaration") or has("authorization")){
    cover({
      center-head([原创性声明])
      v(15pt)
      if has("declaration"){s("declaration")}
      else{
        [本人郑重声明：所呈交的论文（设计），是本人在指导教师的指导下，严格按照学校和学院有关规定完成的。除文中已经标明引用的内容外，本论文（设计）不包含任何其他个人或集体已发表及撰写的研究成果。对本论文（设计）做出贡献的个人和集体，均已在文中以明确方式标明。本人承诺在论文（设计）工作过程中没有伪造数据等行为。若在本论文（设计）中有侵犯任何方面知识产权的行为，由本人承担相应的法律责任。]
      }
      v(20pt)
      align(center,[作者签名：　　　　　指导教师签名：])
      align(center,[日　期：　　年　月　日])
      v(28pt)
      center-head([版权使用授权书])
      v(15pt)
      if has("authorization"){s("authorization")}
      else{[本人完全了解武汉大学有权保留并向有关部门或机构送交本论文（设计）的复印件和电子版，允许本论文（设计）被查阅和借阅。本人授权武汉大学将本论文的全部或部分内容编入有关数据进行检索和传播，可以采用影印、缩印或扫描等复制手段保存和汇编本论文（设计）。]}
      v(16pt)
      set par(first-line-indent:0pt)
      align(center,[作者签名：　　　　　指导教师签名：])
      align(center,[日　期：　　年　月　日])
    })
  }
  let running=block(width:100%,stroke:(bottom:.7pt),inset:(bottom:3pt),center-head(text(tracking:4pt,[武汉大学本科毕业论文（设计）]),size:10.5pt,font:zh-serif,bold:false))
  let folio=fmt=>context align(center,text(counter(page).display(fmt),size:10.5pt,font:zh-serif))
  let body=slots.body
  let children=body.at("children",default:(body,)).filter(x=>x!=none)
  let has-headings=children.any(x=>x.func()==heading)
  if has("abstract") or has("abstract-en") or has-headings{
    set page(..front,header:none,header-ascent:9mm,footer:folio("I"),footer-descent:8mm,numbering:"I")
    counter(page).update(1)
    show heading.where(numbering:none):set text(font:zh-sans,size:18pt,weight:"bold")
    show heading.where(numbering:none):it=>block(width:100%,above:0pt,below:12pt,sticky:true,align(center,it))
    if has("abstract"){
      heading([摘要],numbering:none,outlined:true)
      s("abstract")
      if meta.keywords_list.len()>0{
        v(10pt)
        set par(first-line-indent:0pt)
        [#strong[关键词：]#meta.keywords_list.join("；")]
      }
      next()
    }
    if has("abstract-en"){
      show heading.where(numbering:none):set text(font:latin-serif,size:18pt,weight:"bold")
      heading([ABSTRACT],numbering:none,outlined:true)
      set text(font:latin-serif,lang:"en",size:12pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{
        v(10pt)
        set par(first-line-indent:0pt)
        [#strong[Keywords: ]#meta.keywords_en_list.join("; ")]
      }
      next()
    }
    if has-headings{
      center-head([目　录])
      v(14pt)
      show outline.entry:set text(font:zh-serif,size:12pt)
      show outline.entry.where(level:1):set text(font:zh-serif,size:12pt,weight:"bold")
      show outline.entry:set par(first-line-indent:0pt,leading:11.4pt,spacing:11.4pt)
      outline(title:none,depth:3,indent:2em)
      next()
    }
  }
  set page(..sheet,header:running,header-ascent:9mm,footer:folio("1"),footer-descent:8mm,numbering:"1")
  counter(page).update(1)
  let h-num(..ns)={
    let n=ns.pos()
    if g("heading_style")=="chinese"{
      let x=n.last()
      if n.len()==1{[第#numbering("一",x)章]}
      else if n.len()==2{[第#numbering("一",x)节]}
      else if n.len()==3{numbering("一、",x)}
      else if n.len()==4{numbering("（一）",x)}
      else{numbering("1.",x)}
    }else if n.len()<=4{numbering("1.1",..n)}
    else if n.len()==5{numbering("（1）",n.last())}
    else{numbering("①",n.last())}
  }
  set heading(numbering:h-num)
  show heading.where(level:1):it=>{
    if it.numbering!=none{next()}
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    block(width:100%,above:0pt,below:14pt,sticky:true,align(center,text(it,font:zh-sans,size:18pt,weight:"bold")))
  }
  show heading.where(level:2):it=>block(width:100%,above:10pt,below:10pt,sticky:true,{
    set par(first-line-indent:0pt,leading:7pt,spacing:0pt,justify:false)
    text(it,font:zh-sans,size:14pt,weight:"bold")
  })
  show heading.where(level:3):set text(font:zh-sans,size:12pt,weight:"bold")
  show heading.where(level:4):set text(font:zh-sans,size:12pt,weight:"bold")
  show heading.where(level:5):set text(font:zh-sans,size:12pt,weight:"bold")
  show heading.where(level:6):set text(font:zh-sans,size:12pt,weight:"bold")
  let num(n)=[#counter(heading).get().first().#n]
  show figure.where(kind:image):set figure(supplement:[图],numbering:num)
  show figure.where(kind:table):set figure(supplement:[表],numbering:num,gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
  set table(inset:4pt,align:center+horizon)
  set math.equation(supplement:[式],numbering:n=>[(#num(n))],number-align:right)
  for x in children{
    if x.func()==heading and x.at("depth",default:1)==1{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    x
  }
  let end(t)={next();heading(t,numbering:none,outlined:true)}
  if has("bibliography"){end([参考文献]);render-bib(slots.bibliography,size:12pt,leading:11.4pt,entry-spacing:11.4pt)}
  if has("publications") and not meta.is_blind{end([相关科研成果目录]);s("publications")}
  if has("acknowledgements") and not meta.is_blind{end([致谢]);s("acknowledgements")}
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(supplement:[],numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[附录 #numbering("A",n.first())]}else{[附 #numbering("A1.1",..n)]}
    })
    let app-num(n)=numbering("A1",counter(heading).get().first(),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    for x in s("appendix").at("children",default:(s("appendix"),)).filter(x=>x!=none){
      if x.func()==heading and x.at("depth",default:1)==1{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      x
    }
  }
  if children.any(x=>x.func() in (heading,text,figure,math.equation)){
    page(..sheet,header:none,footer:none,numbering:none,[])
  }
}
