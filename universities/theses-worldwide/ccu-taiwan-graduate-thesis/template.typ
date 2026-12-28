#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let english=meta.lang.starts-with("en")
  let w(en,zh)=if english{en}else{zh}
  let author=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let phd=g("degree")=="doctor"
  let zh-title=if english{g("title_zh")}else{meta.title}
  let en-title=if english{meta.title}else{g("title_en")}
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=seq(slots.body)
  let real=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let heads=body.any(x=>x!=none and x.func()==heading)
  let lead=if english{9pt}else{6pt}
  let face=if english{latin-serif}else{zh-serif}
  let wm=if has("watermark"){
    align(center+horizon,{
      set figure(numbering:none,outlined:false)
      show figure:set figure(numbering:none,outlined:false)
      show figure:it=>it.body
      s("watermark")
    })
  }else{none}
  set document(title:meta.title,author:if author==""{()}else{(author,)})
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:6pt,below:7pt,p.captions)
      p.body
    }else{
      p.body
      block(above:7pt,below:6pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,p.note))}
    p.footnotes
  })
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead)
  let centered(c,size:16pt,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
    text(c,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let paper=(paper:"a4",margin:30mm,header:none,background:wm)
  page(..paper,footer:none,numbering:none,{
    set text(font:zh-serif,size:20pt)
    set par(first-line-indent:0pt,justify:false,leading:10pt,spacing:0pt)
    v(12pt)
    centered([國立中正大學#g("department")],size:20pt)
    v(24pt)
    centered(if phd{[博士學位論文]}else{[碩士學位論文]},size:20pt)
    v(1fr)
    centered(zh-title,size:20pt)
    v(16pt)
    centered(en-title,size:20pt)
    v(1fr)
    if not meta.is_blind{
      align(center,grid(columns:(100pt,auto),align:left+top,row-gutter:12pt,
        [指導教授︰],g("supervisor"),[研 究 生︰],author))
    }
    if g("date")!=""{v(18pt);centered(g("date"),size:20pt)}
    v(30pt)
  })
  let front(t,listed:true)={
    show heading:it=>block(sticky:true,below:calc.max(18pt,lead),centered(it.body,bold:true))
    heading(t,numbering:none,outlined:listed)
  }
  if not meta.is_blind and has("approval"){
    page(..paper,footer:none,numbering:none,s("approval"))
  }
  if not meta.is_blind and has("authorization"){
    page(..paper,footer:none,numbering:none,s("authorization"))
  }
  if not meta.is_blind and has("acknowledgements"){
    page(..paper,footer:none,numbering:none,{
      v(52mm)
      front(w([Acknowledgements],[誌謝辭]),listed:false)
      s("acknowledgements")
    })
  }
  let folio(fmt)=context align(center,text(numbering(fmt,counter(page).get().first()),font:latin-serif,size:10pt))
  if has("abstract") or has("abstract-en") or has("abstract-zh") or heads{
    set page(..paper,footer:folio("i"),footer-descent:8mm,numbering:"i")
    counter(page).update(1)
    let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let zh-abs=if english{s("abstract-zh")}else{merge-primary("abstract-zh")}
    let en-abs=if english{merge-primary("abstract-en")}else{s("abstract-en")}
    if zh-abs not in (none,[]){
      front([摘要])
      {set text(font:zh-serif,lang:"zh",region:"TW");zh-abs}
      if meta.keywords_list.len()>0 and not english{parbreak();[#text([關鍵字：])#meta.keywords_list.join("、")]}
      if en-abs not in (none,[]) or heads{pagebreak(weak:true)}
    }
    if en-abs not in (none,[]){
      front([Abstract])
      {set text(font:latin-serif,lang:"en");en-abs}
      let kw=if english{meta.keywords_list}else{meta.keywords_en_list}
      if kw.len()>0{parbreak();[Keywords: #kw.join("; ")]}
      if heads{pagebreak(weak:true)}
    }
    if heads{
      front(w([Contents],[目次]))
      show outline.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      outline(title:none,depth:3,indent:2em)
      context{if query(figure.where(kind:table)).len()>0{
        pagebreak(weak:true)
        front(w([List of Tables],[表目次]))
        outline(target:figure.where(kind:table),title:none,indent:0pt)
      }}
      context{if query(figure.where(kind:image)).any(f=>f.outlined){
        pagebreak(weak:true)
        front(w([List of Figures],[圖目次]))
        outline(target:figure.where(kind:image),title:none,indent:0pt)
      }}
    }
  }
  if real{pagebreak(weak:true)}
  set page(..paper,footer:if real{folio("1")}else{none},footer-descent:8mm,numbering:if real{"1"}else{none})
  if real{counter(page).update(1)}
  let western=english or g("heading_style")=="western"
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{
      if english{[Chapter #n.first()]}else if western{[第#n.first()章]}else{[第#numbering("一",n.first())章]}
    }else if western{numbering("1.1.",..n)}
    else if n.len()==2{numbering("一、",n.last())}
    else if n.len()==3{numbering("(一)",n.last())}
    else if n.len()==4{numbering("1.",n.last())}
    else if n.len()==5{numbering("(1)",n.last())}
    else{numbering("①",n.last())}
  })
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:0pt)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:2*lead+12pt,sticky:true)
  show heading.where(level:2):set align(center)
  show heading.where(level:2):set block(below:lead+12pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:0pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure(supplement:w([Table],[表]),numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:w([Figure],[圖]),numbering:"1",gap:6pt)
  set figure.caption(separator:h(0.5em))
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  set footnote(numbering:"1")
  set math.equation(numbering:"(1)",supplement:w([Equation],[式]))
  let started=false
  for x in body{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{
      if started{pagebreak(weak:true)}
      counter(footnote).update(0)
    }
    if x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none){started=true}
    x
  }
  let end(t)={pagebreak(weak:true);heading(t,numbering:none,outlined:true)}
  if has("bibliography"){
    end(w([Bibliography],[參考書目]))
    if g("style") in (none,"","apa"){
      let manual=s("bib_manual")
      if manual not in (none,[]){manual;parbreak()}
      for (name,entries) in ((w([Chinese sources],[一、中文部分]),slots.bib_entries.filter(e=>e.lang=="zh")),(w([Western-language sources],[二、西文部分]),slots.bib_entries.filter(e=>e.lang!="zh"))){
        if entries.len()>0{
          heading(level:2,name,numbering:none)
          oni-bib-default(mode:"hanging",entries:entries.sorted(key:e=>e.at("order",default:e.index)),hanging-indent:2em,leading:lead,entry-spacing:lead)
        }
      }
    }else{render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead)}
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#w([Appendix],[附錄]) #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading(w([Appendix],[附錄]),numbering:none)}
    let first=true
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{
        if not first{pagebreak(weak:true)}
        first=false
        counter(footnote).update(0)
      }
      x
    }
  }
}
