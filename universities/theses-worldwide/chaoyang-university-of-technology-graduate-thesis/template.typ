#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let doctoral=m("degree")=="doctor"
  let en=m("language")=="english"
  let digital=m("edition")=="electronic"
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let zhname=if en{private("author_translation")}else{name}
  let enname=if en{name}else{private("author_translation")}
  let zhtitle=if en{m("title_zh")}else{m("title")}
  let entitle=if en{m("title")}else{m("title_en")}
  let zh-degree=if doctoral{[博士論文]}else{[碩士論文]}
  let en-degree=if doctoral{[Dissertation for the Degree of Doctor]}else{[Thesis for the Degree of Master]}
  let date=m("date")
  let dates=date.split("-")
  let valid=dates.len()==2 and dates.first().match(regex("^[0-9]{4}$"))!=none and dates.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none
  let roc=if valid{[中華民國 #str(int(dates.first()) - 1911) 年 #str(int(dates.last())) 月]}else{date}
  let eng-date=if valid{[#("January","February","March","April","May","June","July","August","September","October","November","December").at(int(dates.last()) - 1) #dates.first()]}else{date}
  let watermark=if digital and has(s("watermark")){
    show figure:set figure(outlined:false,numbering:none)
    show figure:f=>f.body
    align(center+horizon,pdf.artifact(s("watermark")))
  }else{none}
  let zh(x)={
    show: oni-passage.with("zh-TW",kind:"emph")
    x
  }
  let english(x)={set text(font:latin-serif,lang:"en",region:"US");x}
  let c(x,size:18pt)=block(width:100%,{
    set text(size:size)
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    align(center,x)
  })
  let cover-line(x,size:18pt)=zh(c(x,size:size))
  let english-line(x,size:18pt)=english(c(x,size:size))
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,left:25mm,right:25mm))
  let cover-sheet=(paper:"a4",margin:(top:24mm,bottom:36mm,left:25mm,right:25mm))
  let names(z,bilingual:false)=zh(block(width:100%,{
    set text(size:z)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    align(center,grid(columns:(auto,auto),align:left+top,column-gutter:2pt,row-gutter:14pt,
      [指導教授：],[#private("supervisor") #if bilingual and has(private("supervisor_en")){[(#private("supervisor_en"))]}],
      [研 究 生：],[#zhname #if bilingual and has(enname){[(#enname)]}],
    ))
  }))
  set document(title:m("title"),author:if name==""{()}else{(name,)})
  set text(font:if en{latin-serif}else{zh-kai},lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"},size:14pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7pt,spacing:7pt)
  page(..cover-sheet,numbering:none,header:none,footer:none,background:watermark,{
    cover-line([朝陽科技大學],size:24pt)
    v(5pt)
    cover-line(m("department"),size:24pt)
    v(1fr)
    cover-line(zh-degree,size:24pt)
    v(1fr)
    cover-line(zhtitle)
    if has(entitle){v(8pt);english-line(entitle)}
    v(2fr)
    if not meta.is_blind{
      names(18pt)
    }
    v(1fr)
    cover-line(roc)
  })
  page(..cover-sheet,numbering:none,header:none,footer:none,background:watermark,{
    cover-line([朝陽科技大學#m("department")],size:20pt)
    if has(m("department_en")){english-line(m("department_en"),size:20pt)}
    english-line([Chaoyang University of Technology],size:20pt)
    v(1fr)
    cover-line(zh-degree,size:20pt)
    english-line(en-degree,size:20pt)
    v(1fr)
    cover-line(zhtitle,size:16pt)
    if has(entitle){v(7pt);english-line(entitle,size:16pt)}
    v(2fr)
    if not meta.is_blind{
      names(16pt,bilingual:true)
    }
    v(1fr)
    cover-line(roc,size:16pt)
    if valid{english-line(eng-date,size:16pt)}
  })
  let form(slot,mark:none)=if not meta.is_blind and has(s(slot)){
    page(..sheet,numbering:none,header:none,footer:none,background:mark,s(slot))
  }
  form("authorization",mark:watermark)
  form("approval")
  form("approval-en")
  let terms=if en{(toc:[Contents],fig:[List of Figures],tab:[List of Tables],ack:[Acknowledgements],bib:[References],appendix:[Appendix],cv:[Curriculum Vitae],symbols:[Nomenclature])}else{(toc:[目錄],fig:[圖目錄],tab:[表目錄],ack:[誌謝],bib:[參考文獻],appendix:[附錄],cv:[簡歷],symbols:[符號說明])}
  let front(t,content,listed:true)={
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:14pt,c(it.body,size:18pt))
    heading(t,numbering:none,outlined:listed)
    content
    pagebreak(weak:true)
  }
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let chapters=nodes(slots.body).any(x=>x.func()==heading)
  let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let abszh=if en{s("abstract-zh")}else{merge-primary("abstract-zh")}
  let absen=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if has(abszh) or has(absen) or chapters or has(s("symbols")) or (not meta.is_blind and has(s("acknowledgements"))){
    set page(..sheet,numbering:"I",number-align:center+bottom,background:watermark,header:none)
    counter(page).update(1)
    let pagenum(loc)={
      let start=query(<cyut-body>).first(default:none)
      if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
    }
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:14pt)
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(pagenum(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    if has(abszh){
      zh(front([摘要],{
        abszh
        let kw=if en{m("keywords_zh").split("、").filter(x=>x!="")}else{meta.keywords_list}
        if kw.len()>0{parbreak();[#strong[關鍵詞：]#kw.join("、")]}
      }))
    }
    if has(absen){
      english(front([Abstract],{
        absen
        let kw=if en{meta.keywords_list}else{meta.keywords_en_list}
        if kw.len()>0{parbreak();[#strong[Keywords:] #kw.join(", ")]}
      }))
    }
    if not meta.is_blind and has(s("acknowledgements")){front(terms.ack,s("acknowledgements"))}
    if chapters{
      front(terms.toc,outline(title:none,depth:3,indent:1em),listed:false)
      context if query(figure.where(kind:table)).any(f=>f.outlined){front(terms.tab,outline(title:none,target:figure.where(kind:table)),listed:false)}
      context if query(figure.where(kind:image)).any(f=>f.outlined){front(terms.fig,outline(title:none,target:figure.where(kind:image)),listed:false)}
    }
    if has(s("symbols")){front(terms.symbols,s("symbols"))}
  }
  set page(..sheet,header:none,background:watermark,numbering:"1",number-align:center+bottom)
  counter(page).update(1)
  [#metadata(none)<cyut-body>]
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{if en{[Chapter #n.first()]}else{[第 #numbering("一",n.first()) 章]}}
    else{numbering("1.1",..n)}
  })
  show heading.where(level:1):set heading(supplement:if en{[Chapter]}else{[章]})
  show heading:it=>{
    let z=(18pt,16pt,14pt).at(it.level - 1,default:14pt)
    set text(size:z,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:0pt)
    block(width:100%,sticky:true,above:14pt,below:7pt,if it.level==1{align(center,it)}else{it})
  }
  show heading.where(level:1):it=>{
    if it.numbering!=none{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    it
  }
  set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:4pt)
  set table(inset:5pt)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))],supplement:if en{[Equation]}else{[式]})
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  slots.body
  if has(s("bibliography")){
    pagebreak(weak:true)
    heading(terms.bib,numbering:none)
    render-bib(s("bibliography"),size:14pt,leading:7pt,entry-spacing:7pt)
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#terms.appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  if has(s("cv")) and not meta.is_blind{pagebreak(weak:true);heading(terms.cv,numbering:none);s("cv")}
}
