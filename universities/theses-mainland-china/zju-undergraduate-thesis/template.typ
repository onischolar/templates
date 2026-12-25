#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let sheet=(paper:"a4",margin:(x:31.75mm,y:25.4mm))
  let leaf(body)=page(..sheet,header:none,footer:none,numbering:none,body)
  let next()=pagebreak(weak:true)
  let recto()={
    if g("duplex")==true{
      [#metadata(none)<zju-common-before>]
      pagebreak(to:"odd",weak:true)
      [#metadata(none)<zju-common-after>]
    }else{next()}
  }
  let blank(p)=query(<zju-common-before>).any(e=>e.location().page()==p - 1) and query(<zju-common-after>).any(e=>e.location().page()==p + 1)
  let center-text(body,size:16pt,font:zh-fangsong,bold:true)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text(body,font:font,size:size,weight:if bold{"bold"}else{"regular"},stroke:if bold and font==zh-fangsong{.15pt+black}else{none})
  }))
  let box-check(on)=box(width:8pt,height:8pt,stroke:.5pt,align(center+horizon,if on{[×]}else{[]}))
  let field(body,bold:false)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.45pt),center-text(body,size:16pt,bold:bold))
  let cover-grid(rows)=align(center,block(width:119mm,grid(columns:(32mm,1fr),column-gutter:3mm,row-gutter:15pt,align:(left+top,center+top),..rows.map(((a,b))=>(a,field(b))).flatten())))
  let continued=(page,last)=>if page>0{context{
    let tab=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if tab!=none and tab.caption!=none{
      let n=numbering(tab.numbering,..tab.counter.at(tab.location()))
      align(center,block(width:100%,{
        set text(font:zh-serif,size:10.5pt,weight:"bold")
        set par(first-line-indent:0pt,leading:5pt,justify:false)
        [表 #n（续）#h(1em)#tab.caption.body]
        v(6pt)
      }))
    }else{[（续）]}
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures
  set text(font:zh-fangsong,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set document(title:meta.title,author:names)
  leaf({
    set par(first-line-indent:0pt,justify:false)
    align(right,text([涉密论文 #box-check(g("classification")=="secret")　公开论文 #box-check(g("classification")!="secret")],size:10.5pt,font:zh-serif))
    v(10mm)
    align(center,image("wordmark.png",width:108mm,alt:"浙江大学"))
    v(14mm)
    align(center,image("crest.png",width:30mm,alt:"浙江大学校徽"))
    v(7mm)
    center-text([本科生毕业论文（设计）],size:26pt)
    v(8mm)
    set text(size:16pt)
    align(center,block(width:119mm,grid(columns:(32mm,1fr),column-gutter:3mm,align:(left+top,center+top),[题目],field(meta.title,bold:true))))
    v(1fr)
    if not meta.is_blind{
      cover-grid((
        ([姓名与学号],(names.first(default:""),g("student_id")).filter(x=>x!="").join("　")),
        ([指导教师],g("supervisor")),
        ([年级与专业],g("year_major")),
        ([所在学院],g("department")),
        ([提交日期],g("date"))
      ))
    }
    v(1fr)
  })
  if g("duplex")==true{recto()}
  let running=context{
    if g("duplex")==true and blank(here().page()){return}
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:0pt)
    block(width:100%,stroke:(bottom:.6pt),inset:(bottom:3pt),align(if calc.odd(here().page()){right}else{left},text(if calc.odd(here().page()){meta.title}else{[浙江大学本科生毕业论文（设计）]},font:zh-serif,size:9pt)))
  }
  let folio=fmt=>context if g("duplex")!=true or not blank(here().page()){align(center,text(counter(page).display(fmt),font:zh-serif,size:9pt))}
  set page(..sheet,header:running,header-ascent:10mm,footer:folio("I"),footer-descent:12mm,numbering:"I")
  counter(page).update(1)
  let front(t)=center-text(t)
  if not meta.is_blind{
    front([毕业论文（设计）原创性声明])
    v(8pt)
    if has("declaration"){s("declaration")}
    else{[本人郑重声明：所呈交的毕业论文（设计）是本人在导师的指导下，严格按照学校和学院有关规定完成的，不存在学术不端行为。除文中特别加以标注和致谢的地方外，本论文（设计）不包含其他个人或集体已经发表或撰写过的研究成果，也不包含为获得浙江大学或其他教育机构的学位或证书而使用过的材料。对本研究做出贡献的个人和集体，均已在文中明确说明并表示谢意。]}
    v(8pt)
    align(right,[毕业论文（设计）作者签名：　　　　　　　　#linebreak()签字日期：　　　年　　月　　日])
    v(24pt)
    front([毕业论文（设计）使用授权书])
    v(8pt)
    if has("authorization"){s("authorization")}
    else{
      [本人完全了解浙江大学有权保留并向国家有关部门或机构送交本论文（设计）的复印件和电子版，允许本论文（设计）被查阅和借阅。本人授权浙江大学可以将本论文（设计）的全部或部分内容编入有关数据库进行检索和传播，可以采用影印、缩印或扫描等复制手段保存、汇编本论文（设计）。]
      [（涉密毕业论文（设计）在解密后适用本授权书。）]
    }
    v(8pt)
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(1fr,1fr),row-gutter:8pt,align:left,[毕业论文（设计）作者签名：],[导师签名：],[签字日期：　年　月　日],[签字日期：　年　月　日])
    recto()
  }
  if not meta.is_blind and has("acknowledgements"){
    front([致谢])
    v(6pt)
    s("acknowledgements")
    recto()
  }
  if has("abstract"){
    front([摘要])
    v(6pt)
    s("abstract")
    if meta.keywords_list.len()>0{
      v(8pt);block({set par(first-line-indent:0pt);strong[关键词：];meta.keywords_list.join("；")})
    }
    recto()
  }
  if has("abstract-en"){
    front([Abstract])
    v(6pt)
    set text(font:latin-serif,lang:"en")
    s("abstract-en")
    if meta.keywords_en_list.len()>0{
      v(8pt);block({set par(first-line-indent:0pt);strong[Keywords: ];meta.keywords_en_list.join("; ")})
    }
    recto()
  }
  if has("preface"){
    front([前言]);s("preface");next()
  }
  let kids=slots.body.at("children",default:(slots.body,)).filter(x=>x!=none)
  let body-headings=kids.any(x=>x.func()==heading)
  if body-headings{
    front([目录])
    v(8pt)
    block({set par(first-line-indent:0pt);text([第一部分　毕业论文（设计）],weight:"bold")})
    show outline.entry:set text(font:zh-fangsong,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(title:none,depth:3,indent:1em)
    next()
  }
  if g("lists")==true{
    context if query(figure.where(kind:image)).any(x=>x.caption!=none){front([插图清单]);outline(title:none,target:figure.where(kind:image));next()}
    context if query(figure.where(kind:table)).any(x=>x.caption!=none){front([附表清单]);outline(title:none,target:figure.where(kind:table));next()}
  }
  if has("symbols"){front([符号和缩略语说明]);s("symbols");next()}
  if body-headings{
    set page(..sheet,header:none,footer:none,numbering:none)
    v(1fr);center-text([第一部分],size:36pt);v(30mm);center-text([毕业论文（设计）],size:26pt);v(1fr)
    recto()
  }
  set page(..sheet,header:running,header-ascent:10mm,footer:folio("1"),footer-descent:12mm,numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  let head-size(n)=(16pt,15pt,14pt,12pt).at(n - 1,default:12pt)
  show heading:it=>{
    let size=head-size(it.level)
    set text(font:zh-fangsong,size:size,weight:"bold",stroke:.15pt+black)
    set par(first-line-indent:0pt,justify:false,leading:20pt - size,spacing:0pt)
    block(width:100%,above:8pt,below:8pt,sticky:true,align(if it.numbering==none{center}else{left},it))
  }
  show heading.where(numbering:none):set align(center)
  set figure.caption(separator:h(1em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure(gap:6pt)
  show figure.where(kind:image):set figure(gap:6pt)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set table(align:center+horizon,inset:(x:4pt,y:3pt))
  set math.equation(supplement:[式],number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt)
  let chapters(src,app:false)={
    set heading(numbering:if app{(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
    }}else{"1.1"})
    show heading.where(level:1):it=>if app{context{
        set text(font:zh-fangsong,size:16pt,weight:"bold",stroke:.15pt+black)
        set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
        block(width:100%,sticky:true,above:8pt,below:8pt,align(center,[
          #numbering(it.numbering,..counter(heading).at(it.location()))
          #linebreak()
          #it.body
        ]))
      }}else{it}
    let num(n)=numbering(if app{"A.1"}else{"1.1"},counter(heading).get().first(),n)
    show figure.where(kind:image):set figure(supplement:[图],numbering:num)
    show figure.where(kind:table):set figure(supplement:[表],numbering:num)
    set math.equation(numbering:n=>[(#numbering(if app{"A-1"}else{"1-1"},counter(heading).get().first(),n))])
    let started=false
    for x in src.at("children",default:(src,)).filter(x=>x!=none){
      if x.func()==heading and x.at("depth",default:1)==1{
        if started{next()}
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        started=true
      }
      x
    }
  }
  chapters(slots.body)
  let end(t)=heading(t,numbering:none,outlined:true)
  if has("bibliography"){
    next();end([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:3pt,entry-spacing:3pt)
  }
  if has("appendix"){
    next()
    counter(heading).update(0)
    chapters(s("appendix"),app:true)
  }
  if not meta.is_blind and has("cv"){
    next();end([作者简历]);s("cv")
  }
}
