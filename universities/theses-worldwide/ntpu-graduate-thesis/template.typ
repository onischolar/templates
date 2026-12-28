#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let en=meta.lang.starts-with("en")
  let w(a,b)=if en{a}else{b}
  let doctor=g("degree")=="doctor"
  let professional=g("degree")=="professional"
  let degree=if doctor{"博士"}else{"碩士"}
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let title-zh=if en{g("title_zh")}else{meta.title}
  let title-en=if en{meta.title}else{g("title_en")}
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=seq(slots.body)
  let real=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let heads=body.any(x=>x!=none and x.func()==heading)
  let full= (
    real or has("abstract") or has("abstract-en") or has("abstract-zh")
    or has("bibliography")
    or has("appendix")
    or (not meta.is_blind and (has("acknowledgements")))
  )
  let face=if en{latin-serif}else if g("main_font")=="kai"{zh-kai}else{zh-serif}
  let wm=if has("watermark"){
    align(center+horizon,{
      set figure(numbering:none,outlined:false)
      show figure:set figure(numbering:none,outlined:false)
      show figure:it=>it.body
      s("watermark")
    })
  }else{none}
  let recto()={
    [#metadata(none)<ntpu-before-blank>]
    pagebreak(to:"odd",weak:true)
    [#metadata(none)<ntpu-after-blank>]
  }
  let blank(p)={
    let tails=query(<ntpu-front-tail>)
    let starts=query(<ntpu-body-start>)
    let transition=tails.len()>0 and starts.len()>0 and p > tails.last().location().page() and p < starts.first().location().page()
    transition or (query(<ntpu-before-blank>).any(m=>m.location().page()==p - 1) and query(<ntpu-after-blank>).any(m=>m.location().page()==p + 1))
  }
  let paper=(paper:"a4",margin:30mm,header:none,background:context if not blank(here().page()){wm})
  set document(title:if meta.title==""{"Thesis"}else{meta.title},author:if candidate==""{()}else{(candidate,)})
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(width:100%,sticky:true,above:6pt,below:7pt,p.captions)
      p.body
    }else{
      p.body
      block(width:100%,above:7pt,below:6pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,p.note))}
    p.footnotes
  })
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let centered(c,size:16pt,bold:false,font:zh-serif)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(c,size:size,font:font,weight:if bold{"bold"}else{"regular"})
  }))
  page(..paper,footer:none,numbering:none,{
    set text(font:zh-kai,size:18pt)
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
    v(15pt)
    centered([國立臺北大學#g("department")],size:20pt,font:zh-kai)
    v(14pt)
    centered(degree+"論文",size:18pt,font:zh-kai)
    v(21mm)
    if not meta.is_blind{centered([指導教授：#g("supervisor")],size:18pt,font:zh-kai)}
    v(1fr)
    centered(if title-zh==""{meta.title}else{title-zh},size:22pt,font:zh-kai)
    v(1fr)
    if not meta.is_blind{centered([研究生：#candidate],size:18pt,font:zh-kai)}
    v(1fr)
    centered(g("date"),size:18pt,font:zh-kai)
    v(25mm)
  })
  if not meta.is_blind and has("approval"){
    page(..paper,background:none,footer:none,numbering:none,s("approval"))
  }
  let last-page=context{
    let m=query(<ntpu-copyright>)
    if m.len()>0{counter(page).at(m.first().location()).first()}
    else{counter(page).final().first()}
  }
  let footer(fmt)=context if not blank(here().page()){align(center,text(numbering(fmt,counter(page).get().first()),font:latin-serif,size:12pt))}
  let front(t,listed:true)={
    show heading:it=>block(sticky:true,below:18pt,centered(it.body,size:16pt,bold:true,font:w(latin-serif,zh-serif)))
    heading(t,numbering:none,outlined:listed)
  }
  if full{
    set page(..paper,footer:footer("i"),footer-descent:8mm,numbering:"i")
    counter(page).update(1)
    if not meta.is_blind and has("acknowledgements"){
      front([致謝])
      s("acknowledgements")
      [#metadata(none)<ntpu-front-tail>]
      pagebreak(weak:true)
    }
    let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let zh-abs=if en{s("abstract-zh")}else{merge-primary("abstract-zh")}
    let en-abs=if en{merge-primary("abstract-en")}else{s("abstract-en")}
    if zh-abs not in (none,[]){
      set page(margin:(x:12mm,top:18mm,bottom:25mm))
      {
        show heading:it=>block(sticky:true,below:8pt,centered(it.body,size:22pt,bold:true))
        heading([國立臺北大學 #g("academic_year") 學年度第 #g("semester") 學期 學位論文提要],numbering:none,outlined:true)
      }
      let form={
        set text(font:zh-serif,size:12pt,lang:"zh",region:"TW")
        set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
        grid(columns:(1fr,33mm),column-gutter:8pt,row-gutter:10pt,align:left+top,[論文題目：#title-zh],[論文頁數：#last-page])
        v(6pt)
        [所組別：#g("department") #g("group_name") #(if not meta.is_blind{[(學號：#g("student_id"))]})]
        v(6pt)
        if not meta.is_blind{
          grid(columns:(1fr,1fr),align:left+top,column-gutter:8pt,[研究生：#candidate],[指導教授：#g("supervisor")])
          v(6pt)
        }
        strong([論文提要內容：])
        {set par(first-line-indent:(amount:2em,all:true),justify:true);zh-abs}
        if not en and meta.keywords_list.len()>0{parbreak();[關鍵字：#meta.keywords_list.join("、")]}
      }
      layout(size=>{
        let h=measure(form,width:size.width - 16pt).height
        block(width:100%,stroke:.75pt,inset:8pt,breakable:true,{
          form
          if h < 646pt{v(646pt - h)}
        })
      })
      [#metadata(none)<ntpu-front-tail>]
      if en-abs not in (none,[]) or heads{pagebreak(weak:true)}
    }
    if en-abs not in (none,[]){
      set page(margin:(x:15mm,top:15mm,bottom:25mm))
      set text(font:latin-serif,lang:"en",size:12pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      front([ABSTRACT])
      centered(upper(title-en),size:12pt,font:latin-serif)
      v(12pt)
      centered([by],size:12pt,font:latin-serif)
      centered(if meta.is_blind{[] }else{if g("author_en")==""{candidate}else{g("author_en")}},size:12pt,font:latin-serif)
      v(12pt)
      centered(g("date_en"),size:12pt,font:latin-serif)
      v(12pt)
      if not meta.is_blind{[ADVISOR(S): #g("supervisor_en")];parbreak()}
      [DEPARTMENT: #upper(g("department_en"))]
      parbreak()
      [MAJOR: #upper(g("major_en"))]
      parbreak()
      let degree-en=if g("degree_en")!=""{g("degree_en")}else{if doctor{"Doctor of Philosophy"}else if professional{"Master"}else{"Master"}}
      [DEGREE: #degree-en]
      v(12pt)
      {set par(first-line-indent:(amount:2em,all:true),justify:true);en-abs}
      let kw=if en{meta.keywords_list}else{meta.keywords_en_list}
      if kw.len()>0{parbreak();[Keywords: #kw.join("; ")]}
      [#metadata(none)<ntpu-front-tail>]
      if heads{pagebreak(weak:true)}
    }
    if heads{
      set page(..paper,footer:footer("i"),footer-descent:8mm,numbering:"i")
      front([目錄],listed:false)
      show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      outline(title:none,depth:3,indent:2em)
      context{
        if query(figure.where(kind:image)).any(f=>f.outlined){
          pagebreak(weak:true)
          front([圖目錄])
          outline(target:figure.where(kind:image),title:none,indent:0pt)
        }
        if query(figure.where(kind:table)).len()>0{
          pagebreak(weak:true)
          front([表目錄])
          outline(target:figure.where(kind:table),title:none,indent:0pt)
        }
        [#metadata(none)<ntpu-front-tail>]
      }
    }
    if real{if g("duplex")==true{recto()}else{pagebreak(weak:true)}}
  }
  let main-footer=context if not blank(here().page()){align(center,text(str(counter(page).get().first()),font:latin-serif,size:12pt))}
  set page(..paper,footer:if full{main-footer}else{none},footer-descent:8mm,numbering:if full{"1"}else{none})
  if full{counter(page).update(1);[#metadata(none)<ntpu-body-start>]}
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{if en{[Chapter #n.first()]}else{[第#numbering("一",n.first())章]}}else{numbering("1.1",..n)}})
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:12pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
  show figure.where(kind:table):set figure(supplement:w([Table],[表]))
  show figure.where(kind:image):set figure(supplement:w([Figure],[圖]))
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  let started=false
  for x in body{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1 and started{
      if g("duplex")==true{recto()}else{pagebreak(weak:true)}
    }
    if x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none){started=true}
    x
  }
  let end(t)={
    if g("duplex")==true{recto()}else{pagebreak(weak:true)}
    heading(t,numbering:none,outlined:true)
  }
  if has("bibliography"){
    end(w([References],[參考文獻]))
    render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){
    if g("duplex")==true{recto()}else{pagebreak(weak:true)}
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#w([Appendix],[附錄]) #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading(w([Appendix],[附錄]),numbering:none)}
    let first=true
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{
        if not first{if g("duplex")==true{recto()}else{pagebreak(weak:true)}}
        first=false
      }
      x
    }
  }
  if full and not meta.is_blind{
    pagebreak(weak:true)
    [#metadata(none)<ntpu-copyright>]
    centered([著作權聲明],size:14pt)
    v(24pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:12pt)
    [論文題目：#title-zh]
    parbreak()
    [論文頁數：#last-page 頁]
    parbreak()
    [系所組別：#g("department") #g("group_name")]
    parbreak()
    [研究生：#candidate]
    parbreak()
    [指導教授：#g("supervisor")]
    parbreak()
    [畢業年月：#g("date")]
    parbreak()
    if has("copyright"){s("copyright")}else if candidate!=""{[本論文著作權為#candidate 所有，並受中華民國著作權法保護。]}
  }
}
