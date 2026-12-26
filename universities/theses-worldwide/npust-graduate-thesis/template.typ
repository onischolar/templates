#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let en=meta.lang.starts-with("en")
  let w(a,b)=if en{a}else{b}
  let doctor=g("degree")=="doctor"
  let degree=if doctor{"博士"}else{"碩士"}
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let title-zh=if en{g("title_zh")}else{meta.title}
  let title-en=if en{meta.title}else{g("title_en")}
  let author-en=if meta.is_blind{""}else{if g("author_en")==""{candidate}else{g("author_en")}}
  let face=if en{latin-serif}else{zh-kai}
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=seq(slots.body)
  let real=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let heads=body.any(x=>x!=none and x.func()==heading)
  let full=real or has("abstract") or has("abstract-en") or has("abstract-zh") or candidate!=""
  let paper=(paper:"a4",margin:(left:30mm,right:25mm,y:25mm),header:none)
  set document(title:if meta.title==""{"Thesis"}else{meta.title},author:if candidate==""{()}else{(candidate,)})
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(width:100%,sticky:true,above:22pt,below:7pt,p.captions)
      p.body
    }else{
      p.body
      block(width:100%,above:7pt,below:22pt,p.captions)
    }
    if p.note!=none{block(above:5pt,align(left,p.note))}
    p.footnotes
  })
  set text(font:face,size:14pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let centered(c,size:18pt,font:zh-kai,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text(c,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let cover()={
    page(paper:"a4",margin:(x:25mm,top:35mm,bottom:25mm),header:none,footer:none,numbering:none,{
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
      centered([國立屏東科技大學#g("department")])
      if en{
        centered(g("department_en"),size:14pt,font:latin-serif)
        centered([National Pingtung University of Science and Technology],size:14pt,font:latin-serif)
      }
      v(14pt)
      centered(degree+"學位論文")
      if en{centered(if doctor{[Ph.D. Dissertation]}else{[Master’s Thesis]},size:14pt,font:latin-serif)}
      v(24pt)
      centered(if title-zh==""{meta.title}else{title-zh},size:18pt)
      v(12pt)
      centered(title-en,size:16pt,font:latin-serif)
      v(1fr)
      if not meta.is_blind{
        centered([指導教授：#g("supervisor")],size:18pt)
        if en and g("supervisor_en")!=""{centered([Advisor: #g("supervisor_en")],size:14pt,font:latin-serif)}
        v(10pt)
        centered([研究生：#candidate],size:18pt)
        if en{centered([Graduate Student: #author-en],size:14pt,font:latin-serif)}
      }
      v(2fr)
      centered(g("date"),size:18pt)
      if en{centered(g("date_en"),size:14pt,font:latin-serif)}
    })
  }
  cover()
  if full{cover()}
  if not meta.is_blind and has("authorization"){page(..paper,footer:none,numbering:none,s("authorization"))}
  if not meta.is_blind and has("approval"){page(..paper,footer:none,numbering:none,s("approval"))}
  let folio(fmt)=context align(center,text(if fmt=="I"{numbering("I",counter(page).get().first())}else{[-#counter(page).get().first()-]},size:14pt,font:latin-serif))
  let total=context counter(page).final().first()
  let front(t,listed:true,gap:8pt)={
    v(5mm)
    show heading:it=>block(sticky:true,below:gap,centered(it.body,size:16pt,font:face,bold:true))
    heading(t,numbering:none,outlined:listed)
  }
  let zh-abs=if en{s("abstract-zh")}else{s("abstract")}
  let en-abs=if en{s("abstract")}else{s("abstract-en")}
  if zh-abs not in (none,[]) or en-abs not in (none,[]) or has("acknowledgements") or heads{
    set page(..paper,footer:folio("I"),footer-descent:28.5pt,numbering:"I")
    counter(page).update(1)
    if zh-abs not in (none,[]){
      front([摘　要])
      set text(font:zh-kai,size:14pt,lang:"zh",region:"TW")
      set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
      if not meta.is_blind{[學號：#g("student_id")];parbreak()}
      grid(columns:(1fr,36mm),align:left+top,column-gutter:8pt,[論文名稱：#title-zh],[總頁數：#total])
      parbreak()
      [學校名稱：國立屏東科技大學]
      parbreak()
      [系（所）別：#g("department")]
      parbreak()
      [畢業時間及摘要別：#if g("academic_year")!=""{[#g("academic_year") 學年度]}#if g("semester")!=""{[第 #g("semester") 學期]}#degree 學位論文摘要]
      parbreak()
      if not meta.is_blind{
        grid(columns:(1fr,1fr),align:left+top,column-gutter:6pt,[研究生：#candidate],[指導教授：#g("supervisor")])
        parbreak()
      }
      [論文摘要內容：]
      {set par(justify:true,first-line-indent:(amount:2em,all:true));zh-abs}
      if not en and meta.keywords_list.len()>0{parbreak();[關鍵詞：#meta.keywords_list.join("、")]}
      if en-abs not in (none,[]) or heads or real or has("acknowledgements"){pagebreak(weak:true)}
    }
    if en-abs not in (none,[]){
      front([Abstract])
      set text(font:latin-serif,size:14pt,lang:"en")
      set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
      if not meta.is_blind{[Student ID: #g("student_id")];parbreak()}
      [Title of thesis: #title-en]
      parbreak()
      [Total page: #total]
      parbreak()
      [Name of Institute: National Pingtung University of Science and Technology]
      parbreak()
      [Department: #g("department_en")]
      parbreak()
      grid(columns:(1fr,1fr),align:left+top,column-gutter:8pt,[Graduate date: #g("date_en")],[Degree Conferred: #if doctor{"Doctor of Philosophy"}else{"Master"}])
      parbreak()
      if not meta.is_blind{
        grid(columns:(1fr,1fr),align:left+top,column-gutter:8pt,[Name of student: #author-en],[Adviser: #g("supervisor_en")])
        parbreak()
      }
      [The contents of abstract in this thesis:]
      {set par(justify:true,first-line-indent:(amount:2em,all:true));en-abs}
      let kw=if en{meta.keywords_list}else{meta.keywords_en_list}
      if kw.len()>0{parbreak();[Keywords: #kw.join("; ")]}
      if heads or real or has("acknowledgements"){pagebreak(weak:true)}
    }
    if not meta.is_blind and has("acknowledgements"){
      front(w([Acknowledgements],[謝誌]),gap:30pt)
      s("acknowledgements")
      if heads or real{pagebreak(weak:true)}
    }
    if heads{
      front(w([Table of Contents],[目錄]),listed:false)
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:3,indent:2em)
      context{
        let figures=query(figure.where(kind:image)).len()>0
        let tables=query(figure.where(kind:table)).len()>0
        if figures or tables{
          pagebreak(weak:true)
          front(w([List of Tables/Figures],[圖表索引]))
          if figures{outline(target:figure.where(kind:image),title:none,indent:0pt)}
          if tables{if figures{v(1em)};outline(target:figure.where(kind:table),title:none,indent:0pt)}
        }
      }
    }
    if real{pagebreak(weak:true)}
  }
  set page(..paper,footer:if real{folio("1")}else{none},footer-descent:28.5pt,numbering:if real{"1"}else{none})
  if real{counter(page).update(1)}
  let formal(n)=numbering("壹",n).replace("贰","貳").replace("叁","參").replace("陆","陸").replace("万","萬").replace("亿","億")
  let chinese=g("heading_style")=="chinese" and not en
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if not chinese{if n.len()==1{numbering("1.",n.first())}else{numbering("1.1",..n)}}
    else if n.len()==1{[#formal(n.first())、]}
    else if n.len()==2{numbering("一、",n.last())}
    else if n.len()==3{numbering("（一）",n.last())}
    else if n.len()==4{numbering("1、",n.last())}
    else{numbering("(1)",n.last())}
  })
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show heading.where(level:1):set align(center)
  show figure.caption:set text(size:14pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:8pt,spacing:0pt,justify:false)
  let chapter-num(n)=[#calc.max(1,counter(heading).get().first())-#n]
  show figure.where(kind:image):set figure(supplement:w([Figure],[圖]),numbering:chapter-num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:w([Table],[表]),numbering:chapter-num,gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(numbering:n=>[(#chapter-num(n))],number-align:right)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  if real{v(5mm);centered(meta.title,size:14pt,font:face,bold:true);v(8pt)}
  let started=false
  for x in body{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{
      if started{pagebreak(weak:true);v(5mm)}
      reset()
    }
    if x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none){started=true}
    x
  }
  let end(t)={pagebreak(weak:true);v(5mm);heading(t,numbering:none,outlined:true)}
  if has("bibliography"){
    end(w([References],[參考文獻]))
    if g("style") in (none,"","china-national-standard-gb-t-7714-2015-numeric"){
      let manual=s("bib_manual")
      if manual not in (none,[]){manual;parbreak()}
      let entries=slots.bib_entries.sorted(key:e=>(if e.lang=="zh"{0}else if e.lang=="ja"{1}else{2},e.at("order",default:e.index)))
      oni-bib-default(mode:"hanging",entries:entries,hanging-indent:2em,leading:8pt,entry-spacing:8pt)
    }else{render-bib(slots.bibliography,size:14pt,leading:8pt,entry-spacing:8pt)}

  }
  if has("symbols"){end(w([Index of Symbols],[符號索引]));s("symbols")}
  if has("appendix"){
    pagebreak(weak:true)
    v(5mm)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#w([Appendix],[附錄]) #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let app-num(n)=numbering("A-1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading(w([Appendix],[附錄]),numbering:none)}
    let first=true
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{
        if not first{pagebreak(weak:true);v(5mm)}
        first=false
        reset()
      }
      x
    }
  }
  if not meta.is_blind and has("vita"){end(w([Vitae],[作者簡介]));s("vita")}
}
