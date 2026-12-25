#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let names=if meta.is_blind{()}else{meta.authors.map(x=>x.name)}
  let sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:20mm))
  let front-sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:20mm))
  let leaf(body)=page(..sheet,header:none,footer:none,numbering:none,body)
  let next()=pagebreak(weak:true)
  let titleline(body,size:16pt,font:zh-sans,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text(body,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let cover-cell(body)=block(width:100%,inset:(bottom:4pt),stroke:(bottom:.5pt),body)
  let cover-fields(rows)=align(center,block(width:120mm,grid(columns:(5.2em,1fr),column-gutter:8pt,row-gutter:12pt,align:(right+top,left+top),..rows.map(((a,b))=>(a,cover-cell(b))).flatten())))
  let continued=(page,last)=>if page>0{context{
    let tab=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if tab!=none and tab.caption!=none{
      let n=numbering(tab.numbering,..tab.counter.at(tab.location()))
      align(center,block(width:100%,{
        set text(font:zh-serif,size:11pt)
        set par(first-line-indent:0pt,justify:false)
        [表 #n（续表）#h(.5em)#tab.caption.body]
        v(6pt)
      }))
    }else{[（续表）]}
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  set document(title:meta.title,author:names)
  let running=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3pt),align(center,text([北京大学本科毕业论文],size:9pt,font:zh-serif)))
  let folio=context align(center,text(counter(page).display(),size:9pt,font:latin-serif))
  if not meta.is_blind{
    leaf({
      set par(first-line-indent:0pt,justify:false)
      v(5mm)
      align(center,image("school-mark.png",width:83.8mm,alt:"北京大学"))
      v(10mm)
      titleline([本科生毕业论文],size:36pt)
      v(18mm)
      grid(columns:(72pt,1fr),column-gutter:5pt,row-gutter:8pt,align:(right+top,center+top),
        text([题目：],size:22pt,font:zh-sans),cover-cell(titleline(meta.title,size:26pt,font:zh-sans,bold:true)),
        [],cover-cell(titleline(g("title_en"),size:26pt,font:latin-serif,bold:true)))
      v(1fr)
      set text(size:15pt,font:zh-serif)
      cover-fields((([姓　名：],names.first(default:"")),([学　号：],g("student_id")),([院　系：],g("department")),([专　业：],g("major")),([导师姓名：],g("supervisor"))))
      v(1fr)
      titleline(g("date"),size:15pt,font:zh-serif)
      v(9mm)
    })
    page(..sheet,header:running,header-ascent:9mm,footer:none,numbering:none,{
      v(26mm)
      titleline([版权声明],size:16pt)
      v(25mm)
      set par(leading:20pt,spacing:20pt)
      if has("copyright"){s("copyright")}
      else{[任何收存和保管本论文各种版本的单位和个人，未经本论文作者同意，不得将本论文转借他人，亦不得随意复制、抄录、拍照或以任何方式传播。否则，引起有碍作者著作权之问题，将可能承担法律责任。]}
    })
  }
  set page(..front-sheet,header:running,header-ascent:9mm,footer:folio,footer-descent:12mm,numbering:none)
  counter(page).update(1)
  let heading-size(n)=(16pt,14pt,12pt,12pt).at(n - 1,default:12pt)
  show heading.where(level:1):set align(center)
  show heading:it=>{
    let size=heading-size(it.level)
    set text(font:zh-sans,size:size,weight:"regular")
    set par(first-line-indent:0pt,justify:false,leading:20pt - size,spacing:0pt)
    block(width:100%,sticky:true,above:if it.level==1{8pt}else{12pt},below:if it.level==1{16pt}else{7pt},align(if it.level==1{center}else{left},it))
  }
  let front(t)=heading(t,numbering:none,outlined:false)
  let end(t)=heading(t,numbering:none,outlined:true)
  if has("abstract"){
    front([摘要])
    v(12pt)
    set par(first-line-indent:0pt)
    s("abstract")
    if meta.keywords_list.len()>0{
      v(12pt);block({set par(first-line-indent:0pt);strong[关键词：];meta.keywords_list.join("，")})
    }
    next()
  }
  if has("abstract-en"){
    front([ABSTRACT])
    v(12pt)
    set text(font:latin-serif,lang:"en")
    set par(first-line-indent:0pt)
    s("abstract-en")
    if meta.keywords_en_list.len()>0{
      v(12pt);block({set par(first-line-indent:0pt);strong[KEY WORDS: ];meta.keywords_en_list.join(", ")})
    }
    next()
  }
  let nodes=slots.body.at("children",default:(slots.body,)).filter(x=>x!=none)
  if nodes.any(x=>x.func()==heading){
    titleline([目　录],size:18pt,bold:true)
    show outline.entry:set text(font:zh-serif,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(depth:3,title:none,indent:1em)
    next()
  }
  counter(page).update(1)
  counter(heading).update(0)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:11pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
  show figure.where(kind:table):set figure(gap:6pt)
  show figure.where(kind:image):set figure(gap:6pt)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set table(inset:(x:4pt,y:3pt),align:center+horizon)
  set math.equation(supplement:[式],number-align:right)
  let note-mark(n)=context{
    let notes=query(footnote)
    let anchor=notes.find(x=>counter(footnote).at(x.location()).first()==n)
    let page=if anchor==none{here().page()}else{anchor.location().page()}
    let k=notes.filter(x=>x.location().page()==page).position(x=>counter(footnote).at(x.location()).first()==n)
    numbering("①",if k==none{n}else{k+1})
  }
  set footnote(numbering:note-mark)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt)
  let chapters(body,app:false)={
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if app{
        if n.len()==1{[附录 #numbering("A",n.first())]}else{[附录#numbering("A.1",..n)：]}
      }else if n.len()==1{[第#numbering("一",n.first())章]}else{numbering("1.1",..n)}
    })
    let number(n)=numbering(if app{"A.1"}else{"1.1"},counter(heading).get().first(),n)
    show figure.where(kind:image):set figure(supplement:[图],numbering:number)
    show figure.where(kind:table):set figure(supplement:[表],numbering:number)
    set math.equation(numbering:n=>[(#number(n))])
    let started=false
    for x in body.at("children",default:(body,)).filter(x=>x!=none){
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
  if has("bibliography"){
    next();end([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)
  }
  if has("appendix"){
    next();counter(heading).update(0)
    chapters(s("appendix"),app:true)
  }
  if not meta.is_blind{
    if has("acknowledgements"){
      next();end([致谢]);s("acknowledgements")
    }
    if g("declaration_signed")!=true{
      next()
      end([北京大学学位论文原创性声明和使用授权说明])
      titleline([原创性声明],size:14pt,bold:true)
      if has("declaration"){s("declaration")}
      else{[本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品或成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本声明的法律结果由本人承担。]}
      v(14pt)
      align(right,[论文作者签名：　　　　　　　　#linebreak()日期：　　　年　　月　　日])
      v(16pt)
      titleline([学位论文使用授权说明],size:14pt,bold:true)
      if has("authorization"){s("authorization")}
      else{
        [本人完全了解北京大学关于收集、保存、使用学位论文的规定，即：]
        list([按照学校要求提交学位论文的印刷本和电子版本；],[学校有权保存学位论文的印刷本和电子版，并提供目录检索与阅览服务，在校园网上提供服务；],[学校可以采用影印、缩印、数字化或其它复制手段保存论文；])
      }
      v(14pt)
      align(right,[论文作者签名：　　　　　　导师签名：　　　　　　#linebreak()日期：　　　年　　月　　日])
    }
  }
}
