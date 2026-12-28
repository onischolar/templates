#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let g(k,d:"")=meta.at(k,default:d)
  let q(k)=k in slots
  let blind=meta.is_blind
  let family=latin-serif+(if g("font_style")=="song"{zh-serif}else{zh-kai})
  let sz=if g("body_size")=="13"{13pt}else{12pt}
  let lift=if g("language")=="en"{sz*.725}else{sz*.95}
  let phd=g("degree")=="doctoral"
  let degree=if phd{"博士論文"}else{"碩士論文"}
  let degree-en=if phd{"Doctoral Dissertation"}else{"Master Thesis"}
  let mode=g("edition")
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let anon(k)=if blind{""}else{g(k)}
  let english=g("language")=="en"
  let zh-title=if english{g("other_title")}else{meta.title}
  let en-title=if english{meta.title}else{g("other_title")}
  let both=(paper:"a4",margin:(top:40mm,bottom:30mm,x:30mm),header:none,footer:none,numbering:none)
  let sheet=(paper:"a4",margin:(top:30mm,bottom:20mm,x:30mm),header:none,numbering:none)
  let ink(c,size:12pt,step:6pt,face:family,w:"regular")={
    set text(font:face,size:size,top-edge:1em,bottom-edge:0pt,weight:w)
    set par(first-line-indent:0pt,spacing:step,leading:step,justify:false)
    c
  }
  let cen(c,..args)=align(center,ink(c,..args))
  let pg(c,fill:white)=page(..both,fill:fill,c)
  let tpage(outer:false)={
    let fs=if outer{18pt}else{24pt}
    cen("國立臺灣科技大學"+g("department"),size:18pt,step:9pt)
    cen(degree,size:18pt,step:9pt)
    v(6pt)
    cen(g("department_en"),size:14pt,step:7pt,face:latin-serif)
    cen([National Taiwan University of Science and Technology],size:16pt,step:8pt,face:latin-serif)
    cen(degree-en,size:16pt,step:8pt,face:latin-serif)
    v(1fr)
    if zh-title!=""{cen(zh-title,size:fs,step:fs/2,w:if outer{"regular"}else{"bold"})}
    if en-title!=""{cen(en-title,size:fs,step:fs/2,face:latin-serif,w:if outer{"regular"}else{"bold"})}
    v(1fr)
    if not blind{
      cen(names.join("、"),size:18pt,step:9pt)
      cen(anon("author_translation"),size:18pt,step:9pt,face:latin-serif)
      v(1fr)
      if anon("advisor")!=""{cen([指導教授：#anon("advisor")],size:18pt,step:9pt)}
      if anon("advisor_en")!=""{cen([Advisor: #anon("advisor_en")],size:18pt,step:9pt,face:latin-serif)}
    }
    v(1fr)
    if g("date_zh")!=""{cen(g("date_zh"),size:18pt,step:9pt)}
    if g("date_en")!=""{cen(g("date_en"),size:18pt,step:9pt,face:latin-serif)}
  }
  set document(title:meta.title,author:names)
  if mode=="jacket"{
    if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}else{pg(tpage(outer:true))}
  }else if mode=="spine"{
    let width=calc.max(8,g("spine_width",d:16))*1mm
    let vline(x,n)=stack(dir:ttb,spacing:1pt,..x.clusters().map(c=>cen(c,size:n,step:0pt)))
    page(width:width,height:297mm,margin:(x:1mm,y:13mm),header:none,footer:none,numbering:none,{
      align(center,vline("國立臺灣科技大學"+g("department"),10pt));v(1fr)
      align(center,vline(degree,11pt));v(1fr)
      align(center,vline(zh-title,12pt));v(1fr)
      if not blind{align(center,vline(names.join("、"),10pt))}
      align(center,cen(g("graduation_year"),size:9pt))
    })
  }else{
    if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}else{pg(tpage(outer:true))}
    pg(tpage())
    if not blind{
      for k in ("recommendation_pdf","approval_pdf"){
        if g(k)!=""{oni-embed-pdf-pages(g(k),pages:(1,))}
      }
    }
    set page(..sheet,footer:context cen(counter(page).display("I"),size:10.5pt,face:latin-serif),footer-descent:8mm)
    counter(page).update(1)
    set text(font:family,size:sz,top-edge:1em,bottom-edge:0pt,lang:if english{"en"}else{"zh"},region:if english{none}else{"TW"})
    set par(first-line-indent:(amount:if english{2.5em}else{2em},all:true),leading:lift,spacing:lift,justify:true)
    let next()=pagebreak(weak:true)
    let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
    let body=nodes(slots.body)
    let root(x)=x.func()==heading and x.depth==1
    let front(c,listed:true)={next();heading(c,numbering:none,outlined:listed)}
    show heading: it=>{
      let l=it.level
      let label=context if it.numbering!=none{counter(heading).display(it.numbering)}
      let line=ink([#label #it.body],size:if l==1{20pt}else{18pt},step:if l==1{10pt}else{9pt},w:"bold")
      block(width:100%,sticky:true,above:if l==1{13pt}else{8pt},below:if it.numbering==none{2*(sz+lift)}else{6pt},inset:(left:if l>2{(l - 2)*.75em}else{0pt}),align(if l==1{center}else{left},line))
    }
    let keywords(en)={
      let xs=if en{meta.keywords_en_list}else{meta.keywords_list}
      if xs.len()>0{v(1em);ink([#strong(if en{[Keywords: ]}else{[關鍵詞：]})#xs.join(if en{"; "}else{"、"})])}
    }
    if q("abstract"){
      next();if zh-title!=""{cen(zh-title,size:24pt,step:12pt,w:"bold")}
      if not blind{
        if names.len()>0{cen([研 究 生：#names.join("、")])}
        if anon("advisor")!=""{cen([指導教授：#anon("advisor")])}
      }
      if g("date_zh")!=""{cen([時 間：#g("date_zh")])}
      heading([論文摘要],numbering:none);slots.abstract;keywords(false)
    }
    if q("abstract-en"){
      next();if en-title!=""{cen(en-title,size:24pt,step:12pt,w:"bold",face:latin-serif)};heading([ABSTRACT],numbering:none);{set text(font:latin-serif,lang:"en");set par(leading:sz*.725,spacing:sz*.725);slots.at("abstract-en");keywords(true)}
    }
    if not blind and q("acknowledgements"){front([誌謝]);slots.acknowledgements}
    if body.any(root){
      front([目錄])
      show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[
        #it.body() #h(.35em)#box(width:1fr,it.fill)#h(.35em)
        #context {
          let cut=query(<ntust-content-start>).at(0,default:none)
          let f=if cut!=none and it.element.location().page()>=cut.location().page(){"1"}else{"I"}
          numbering(f,..counter(page).at(it.element.location()))
        }
      ]))
      outline(title:none,depth:4,indent:1.2em)
      if q("symbols"){front([符號索引]);slots.symbols}
      context{
        let f=figure.where(kind:image)
        let t=figure.where(kind:table)
        let nf=query(f).len();let nt=query(t).len()
        if nf+nt>=5{
          if nf>0{front([圖目錄]);outline(title:none,target:f)}
          if nt>0{front([表目錄]);outline(title:none,target:t)}
        }
      }
    }
    next()
    set page(..sheet,footer:context cen(counter(page).display("1"),size:10.5pt,face:latin-serif),footer-descent:8mm)
    counter(page).update(1);[#metadata(none)<ntust-content-start>]
    set heading(numbering:(..ns)=>{
      let a=ns.pos()
      if english{if a.len()==1{numbering("1.",a.first())}else{numbering("1.1",..a)}}
      else{numbering(("一、","(一)","1.","(1)").at(calc.min(a.len(),4)-1),a.last())}
    })
    let pics=figure.where(kind:image)
    let tabs=figure.where(kind:table)
    set figure.caption(separator:h(1em))
    show pics:set figure(supplement:if english{[Figure]}else{[圖]})
    show tabs:set figure(supplement:if english{[Table]}else{[表]})
    show tabs:set figure.caption(position:top)
    show figure.caption:set align(center)
    show figure.caption:set text(size:10.5pt)
    show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    show table:set text(size:10.5pt)
    show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    set math.equation(numbering:"(1)",number-align:right)
    let ch=0
    for x in body{
      if root(x){
        if ch>0{next()};ch+=1
        counter(pics).update(0);counter(tabs).update(0)
        x
      }else{
        let numeric(i)=numbering("1-1",calc.max(1,ch),i)
        set figure(numbering:numeric)
        x
      }
    }
    if slots.bibliography!=none and slots.bibliography!=[]{front([參考文獻]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)}
    if q("appendix"){
      front([附錄]);{set heading(numbering:"A.1");counter(heading).update(0);slots.appendix}
    }
  }
}
