#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let en=meta.lang.starts-with("en")
  let doctor=g("degree")=="doctor"
  let degree=if doctor{"博士"}else{"碩士"}
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let author-en=if meta.is_blind{""}else{if g("author_en")==""{candidate}else{g("author_en")}}
  let title-zh=if en{g("title_zh")}else{meta.title}
  let title-en=if en{meta.title}else{g("title_en")}
  let zh-face=zh-kai
  let face=if en{latin-serif}else{zh-face}
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=seq(slots.body)
  let real=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let heads=body.any(x=>x!=none and x.func()==heading)
  let wm=if has("watermark"){
    align(center+horizon,{
      set figure(numbering:none,outlined:false)
      show figure:set figure(numbering:none,outlined:false)
      show figure:it=>it.body
      s("watermark")
    })
  }else{none}
  let paper=(paper:"a4",margin:25mm,header:none,background:wm)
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
  let centered(c,size:18pt,font:zh-face,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
    text(c,size:size,font:font,weight:if bold{"bold"}else{"regular"})
  }))
  let eng(c,size:14pt,bold:false)=centered(c,size:size,font:latin-serif,bold:bold)
  page(paper:"a4",margin:(top:30mm,bottom:30mm,x:31.7mm),header:none,numbering:none,footer:none,background:wm,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
    v(10pt)
    centered([中國文化大學#g("college")#g("department")])
    v(10pt)
    centered(degree+"論文")
    v(10pt)
    eng(if doctor{[Doctor’s Dissertation]}else{[Master’s Thesis]})
    if g("department_en")!=""{eng(g("department_en"))}
    if g("college_en")!=""{eng(g("college_en"))}
    eng([Chinese Culture University])
    v(1fr)
    centered(if title-zh==""{meta.title}else{title-zh})
    v(9pt)
    eng(title-en)
    v(1fr)
    if not meta.is_blind{
      centered([指導教授：#g("supervisor")])
      eng([Advisor: #g("supervisor_en")])
      v(10pt)
      centered([研 究 生：#candidate])
      eng([Graduate Student: #author-en])
    }
    v(16pt)
    centered(g("date"))
    eng(g("date_en"))
  })
  if not meta.is_blind and has("approval"){
    page(paper:"a4",margin:(x:31.7mm,y:15mm),header:none,numbering:none,footer:none,background:wm,s("approval"))
  }else if real and not meta.is_blind and g("approval_page")==true{
    page(paper:"a4",margin:(x:31.7mm,y:15mm),header:none,numbering:none,footer:none,background:wm,{
      centered([中國文化大學],size:48pt,bold:true)
      v(12pt)
      centered(degree+"學位論文",size:18pt,bold:true)
      v(1fr)
      centered(title-zh,size:22pt,bold:true)
      v(1fr)
      centered([研究生：#candidate],size:18pt)
      v(10pt)
      centered([經考試合格特此證明],size:20pt)
      v(1fr)
      set text(font:zh-face,size:16pt)
      set par(first-line-indent:0pt,justify:false)
      let sign(label)=grid(columns:(35mm,1fr),align:left+top,label,line(length:100%,stroke:.5pt))
      sign([口試委員：])
      v(16pt)
      line(length:100%,stroke:.5pt)
      v(16pt)
      line(length:100%,stroke:.5pt)
      if doctor{v(16pt);line(length:100%,stroke:.5pt);v(16pt);line(length:100%,stroke:.5pt)}
      v(20pt)
      sign([指導教授：])
      v(12pt)
      sign([所長：])
      v(12pt)
      centered(g("defence_date"),size:18pt)
    })
  }
  let folio(fmt)=context align(center,text(numbering(fmt,counter(page).get().first()),font:latin-serif,size:12pt))
  let front(t,listed:true)={
    show heading:it=>block(sticky:true,below:18pt,centered(it.body,size:16pt,font:face,bold:true))
    heading(t,numbering:none,outlined:listed)
  }
  if has("abstract") or has("abstract-en") or has("abstract-zh") or heads or has("acknowledgements"){
    set page(..paper,numbering:"i",footer:folio("i"),footer-descent:8mm)
    counter(page).update(1)
    if not meta.is_blind and has("acknowledgements"){
      front([謝辭])
      s("acknowledgements")
      if has("abstract") or has("abstract-en") or has("abstract-zh") or heads or real{pagebreak(weak:true)}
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
      centered(title-zh,size:14pt,bold:true)
      align(left,text(if g("date_abstract")==""{g("date")}else{g("date_abstract")},font:zh-face,size:12pt))
      if not meta.is_blind{
        align(right,text([研究生：#candidate],font:zh-face,size:12pt))
        align(right,text([指導教授：#g("supervisor")],font:zh-face,size:12pt))
      }
      v(12pt)
      {show heading:it=>block(sticky:true,below:12pt,centered(it.body,size:12pt,bold:true));heading([摘要],numbering:none)}
      {set text(font:zh-face,lang:"zh",region:"TW");zh-abs}
      if not en and meta.keywords_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);strong([關鍵詞：#meta.keywords_list.join("、")])})}
      if en-abs not in (none,[]) or heads or real{pagebreak(weak:true)}
    }
    if en-abs not in (none,[]){
      set text(font:latin-serif,lang:"en")
      eng(title-en,size:14pt,bold:true)
      align(left,g("date_en"))
      if not meta.is_blind{
        align(right,[Graduate: #author-en])
        align(right,[Advisor: #g("supervisor_en")])
      }
      v(12pt)
      {show heading:it=>block(sticky:true,below:12pt,eng(it.body,size:12pt,bold:true));heading([Abstract],numbering:none)}
      en-abs
      let kw=if en{meta.keywords_list}else{meta.keywords_en_list}
      if kw.len()>0{v(12pt);block({set par(first-line-indent:0pt);strong([Key Words: #kw.join("; ")])})}
      if heads or real{pagebreak(weak:true)}
    }
    if heads{
      front([目錄])
      show outline.entry:set text(font:zh-face,size:12pt)
      show outline.entry.where(level:1):set text(size:14pt,weight:"bold")
      show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      outline(title:none,depth:3,indent:2em)
      context{
        if query(figure.where(kind:table)).len()>0{
          pagebreak(weak:true)
          front([表次])
          outline(target:figure.where(kind:table),title:none,indent:0pt)
        }
        if query(figure.where(kind:image)).any(f=>f.outlined){
          pagebreak(weak:true)
          front([圖次])
          outline(target:figure.where(kind:image),title:none,indent:0pt)
        }
      }
    }
    if real{pagebreak(weak:true)}
  }
  set page(..paper,numbering:if real{"1"}else{none},footer:if real{folio("1")}else{none},footer-descent:8mm)
  if real{counter(page).update(1)}
  let formal(n)=numbering("壹",n).replace("贰","貳").replace("叁","參").replace("陆","陸").replace("万","萬").replace("亿","億")
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[第#formal(n.first())章]}
    else if n.len()==2{[第#numbering("一",n.last())節]}
    else if n.len()==3{numbering("一、",n.last())}
    else if n.len()==4{numbering("（一）",n.last())}
    else if n.len()==5{numbering("1.",n.last())}
    else if n.len()==6{numbering("(1)",n.last())}
    else{numbering("①",n.last())}
  })
  show heading:set text(font:face,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:18pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set align(center)
  show heading.where(level:2):set block(above:30pt,below:6pt,sticky:true)
  show figure.caption:set text(size:12pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  let started=false
  for x in body{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1 and started{pagebreak(weak:true)}
    if x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none){started=true}
    x
  }
  let end(t)={pagebreak(weak:true);heading(t,numbering:none,outlined:true)}
  if has("bibliography"){
    end([引用文獻])
    if g("style") in (none,"","apa"){
      let manual=s("bib_manual")
      if manual not in (none,[]){manual;parbreak()}
      let entries=slots.bib_entries.sorted(key:e=>(if e.lang=="zh"{0}else{1},e.at("order",default:e.index)))
      oni-bib-default(mode:"hanging",entries:entries,hanging-indent:2em,leading:2pt,entry-spacing:14pt)
    }else{render-bib(slots.bibliography,size:12pt,leading:2pt,entry-spacing:14pt,hanging-indent:2em)}
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[附錄 #numbering("A",n.first())　]}else{numbering("A.1",..n)}})
    set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A1",counter(heading).get().first(),n))])
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附錄],numbering:none)}
    let first=true
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{
        if not first{pagebreak(weak:true)}
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        first=false
      }
      x
    }
  }
  if not meta.is_blind and has("vita"){end([個人小傳]);s("vita")}
}
