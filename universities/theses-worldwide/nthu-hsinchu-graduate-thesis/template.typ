#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let q(k)=k in slots
  let blind=meta.is_blind
  let family=latin-text.slice(0,2)+cjk-faces.at("zh-TW").emph+latin-text.slice(2)+zh-kai
  let phd=g("degree")=="doctoral"
  let degree=if phd{"博士論文"}else{"碩士論文"}
  let degree-en=if phd{"Doctoral Dissertation"}else{"Master’s Thesis"}
  let mode=g("edition")
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let anon(k)=if blind{""}else{g(k)}
  let english=g("language")=="en"
  let zh-title=if english{g("other_title")}else{meta.title}
  let en-title=if english{meta.title}else{g("other_title")}
  let both=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,x:31.8mm),header:none,footer:none,numbering:none)
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,x:30mm),header:none,numbering:none)
  let ink(c,size:12pt,step:6pt,face:family,w:"regular")={
    set text(font:face,size:size,top-edge:1em,bottom-edge:0pt,weight:w)
    set par(first-line-indent:0pt,spacing:step,leading:step,justify:false)
    c
  }
  let cen(c,..args)=align(center,ink(c,..args))
  let pg(c,fill:white)=page(..both,fill:fill,c)
  let tpage={
    cen([國　立　清　華　大　學],size:24pt,step:12pt)
    cen([National Tsing Hua University],size:24pt,step:12pt,face:latin-serif)
    v(1fr)
    cen(degree,size:24pt,step:12pt)
    cen(degree-en,size:24pt,step:12pt,face:latin-serif)
    v(1fr)
    if zh-title!=""{cen(zh-title,size:20pt,step:10pt)}
    if en-title!=""{cen(en-title,size:20pt,step:10pt,face:latin-serif)}
    v(1fr)
    pad(left:17mm,ink({
      [系所別：#g("department")];parbreak()
      [Dept./Grad. Inst.: #g("department_en")];parbreak()
      [學號 Student ID.：#anon("student_id")];parbreak()
      [研究生 Author：#names.join("、")　#anon("author_translation")];parbreak()
      [指導教授 Advisor：#anon("advisor")　#anon("advisor_en")]
    },size:18pt,step:9pt))
    v(1fr)
    if g("date_zh")!=""{cen(g("date_zh"),size:18pt,step:6pt)}
    if g("date_en")!=""{cen(g("date_en"),size:18pt,step:6pt,face:latin-serif)}
  }
  set document(title:meta.title,author:names)
  if mode=="jacket"{
    pg(tpage,fill:if phd{rgb("#dcebf6")}else{rgb("#f4ebcd")})
  }else if mode=="spine"{
    let width=calc.max(8,g("spine_width",d:16))*1mm
    let vline(x,n)=stack(dir:ttb,spacing:1pt,..x.clusters().map(c=>cen(c,size:n,step:0pt)))
    page(width:width,height:297mm,margin:(x:1mm,y:13mm),header:none,footer:none,numbering:none,{
      align(center,vline("國立清華大學"+g("department"),10pt));v(1fr)
      align(center,vline(degree,11pt));v(1fr)
      align(center,vline(zh-title,12pt));v(1fr)
      if not blind{align(center,vline(names.join("、"),10pt))}
      align(center,cen(g("graduation_year"),size:9pt))
    })
  }else{
    pg(tpage)
    if mode=="paper"{pg([])}
    pg(tpage)
    if not blind{
      for k in ("license_pdf","recommendation_pdf","approval_pdf"){
        if g(k)!=""{oni-embed-pdf-pages(g(k),pages:(1,))}
      }
    }
    set page(..sheet,footer:context cen(counter(page).display("i"),size:10.5pt,face:latin-serif),footer-descent:8mm)
    counter(page).update(1)
    set text(font:family,size:12pt,top-edge:1em,bottom-edge:0pt,lang:if english{"en"}else{"zh"},region:if english{none}else{"TW"})
    set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
    let next()=pagebreak(weak:true)
    let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
    let body=nodes(slots.body)
    let root(x)=x.func()==heading and x.depth==1
    let front(c,listed:true)={next();heading(c,numbering:none,outlined:listed)}
    show heading: it=>{
      let l=it.level
      let line=if it.numbering==none{align(center,ink(it.body,size:16pt,w:"bold"))}else{
        ink([#context counter(heading).display(it.numbering)#h(1em)#it.body],size:(16pt,14pt,12pt,12pt).at(calc.min(l,4)-1),step:5pt,w:"bold")
      }
      block(width:100%,above:if l==1{13pt}else{8pt},below:6pt,sticky:true,line)
    }
    let keywords(en)={
      let xs=if en{meta.keywords_en_list}else{meta.keywords_list}
      if xs.len()>0{v(1em);ink([#strong(if en{[Keywords: ]}else{[關鍵詞：]})#xs.join(if en{"; "}else{"、"})])}
    }
    if q("abstract"){front([中文摘要]);slots.abstract;keywords(false)}
    if q("abstract-en"){
      front([英文摘要]);{set text(font:latin-serif,lang:"en");slots.at("abstract-en");keywords(true)}
    }
    if not blind and q("preface"){front([序言]);slots.preface}
    if not blind and q("acknowledgements"){front([誌謝辭]);slots.acknowledgements}
    if body.any(root){
      front([目次])
      show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[
        #it.body() #h(.35em)#box(width:1fr,it.fill)#h(.35em)
        #context {
          let cut=query(<nthu-content-start>).at(0,default:none)
          let f=if cut!=none and it.element.location().page()>=cut.location().page(){"1"}else{"i"}
          numbering(f,..counter(page).at(it.element.location()))
        }
      ]))
      outline(title:none,depth:4,indent:1.2em)
      context{
        let f=figure.where(kind:image).before(<nthu-main-end>)
        let t=figure.where(kind:table).before(<nthu-main-end>)
        if query(f).len()>0{front([圖次]);outline(title:none,target:f)}
        if query(t).len()>0{front([表次]);outline(title:none,target:t)}
      }
    }
    next()
    set page(..sheet,footer:context cen(counter(page).display("1"),size:10.5pt,face:latin-serif),footer-descent:8mm)
    counter(page).update(1);[#metadata(none)<nthu-content-start>]
    set heading(numbering:(..ns)=>{
      let a=ns.pos()
      if a.len()==1{if english{[Chapter #a.first()]}else{[第#numbering("一",a.first())章]}}else{numbering("1.1",..a)}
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
    let sec=0
    for x in body{
      if x.func()==heading and x.depth<=2{
        if x.depth==1{if ch>0{next()};ch+=1;sec=0}else{sec+=1}
        counter(pics).update(0);counter(tabs).update(0)
        x
      }else{
        let numeric(i)=if sec>0{numbering("1-1-1",calc.max(1,ch),sec,i)}else{numbering("1-1",calc.max(1,ch),i)}
        set figure(numbering:numeric)
        x
      }
    }
    [#metadata(none)<nthu-main-end>]
    if slots.bibliography!=none and slots.bibliography!=[]{front([參考文獻]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)}
    if q("appendix"){
      front([附錄]);{set heading(numbering:"A.1");counter(heading).update(0);slots.appendix}
    }
  }
}
