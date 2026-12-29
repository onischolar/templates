#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let doc=m("degree")=="doctor"
  let en=m("layout")=="en"
  let paper=m("edition")=="print"
  let degree=if en {if doc {[Doctoral Dissertation]}else{[Master's Thesis]}}else{if doc {[博士論文]}else{[碩士論文]}}
  let candidate=if meta.is_blind {""}else{meta.authors.map(a=>a.name).first(default:"")}
  let title=m("title")
  let private(k)=if meta.is_blind {""}else{m(k)}
  let face=if en{latin-serif}else{zh-serif}
  let cover-face=if en{latin-serif}else{zh-kai}
  let sheet=(paper:"a4",margin:3cm)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=slots.body
  let chunks=seq(body)
  let chapters=chunks.any(x=>x.func()==heading)
  let work=body not in (none,[],[ ])
  let centered(c,size:14pt,face:face,weight:"bold",style:"normal",leading:4pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:leading,spacing:0pt,justify:false)
    align(center,text(font:face,size:size,weight:weight,style:style,c))
  })
  let mark=align(center+horizon,pdf.artifact(image("assets/watermark.jpg",width:5cm,alt:"國立東華大學浮水印")))
  let cover(print:false)={
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
    v(32pt)
    if en {
      centered(m("department_en"),size:18pt,weight:"regular",face:cover-face,leading:9pt)
      v(8pt)
      centered([National Dong Hwa University],size:18pt,weight:"regular",face:cover-face)
    }else{
      centered([國立東華大學#m("department")],size:24pt,weight:"regular",face:cover-face,leading:12pt)
    }
    v(20pt)
    centered(degree,size:if en{18pt}else{24pt},weight:"regular",face:cover-face)
    v(if en{34pt}else{81pt})
    if en {
      centered(if m("title_en")==""{title}else{m("title_en")},size:14pt,face:latin-serif,style:"italic")
    }else{
      centered(title,size:24pt,face:cover-face)
      if m("title_en")!=""{v(3pt);centered(m("title_en"),size:14pt,face:latin-serif,style:"italic")}
    }
    v(1fr)
    if print {align(center,image("assets/logo.png",width:5cm,alt:"國立東華大學校徽"));v(5mm)}
    if en{
      centered([Author: #if private("author_en")!=""{private("author_en")}else{candidate}],size:18pt,face:cover-face,weight:"regular")
      v(5pt)
      centered([Advisor: #private("supervisor_en")],size:18pt,face:cover-face,weight:"regular")
      v(41pt)
      centered(m("date_en"),size:18pt,face:cover-face,weight:"regular")
    }else{
      centered([研究生：#candidate],size:22pt,face:cover-face,weight:"regular")
      v(5pt)
      centered([指導教授：#private("supervisor")],size:22pt,face:cover-face,weight:"regular")
      v(41pt)
      centered([中華民國 #m("date")],size:22pt,face:cover-face,weight:"regular")
    }
    v(if print{14pt}else{40pt})
  }
  let next()=if paper{[#metadata(none) <ndhu-end>];pagebreak(to:"odd",weak:true)}else{pagebreak(weak:true)}
  let blank()={
    let now=here().page()
    query(<ndhu-end>).any(e=>calc.odd(e.location().page()) and now==e.location().page()+1)
  }
  let folio(style)=context {if not blank(){align(center,counter(page).display(style))}}
  let bg= context {if not blank(){mark}}
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
  if paper {
    page(..sheet,numbering:none,header:none,footer:none,background:none,cover(print:true))
    page(..sheet,numbering:none,header:none,footer:none,background:none,[])
  }
  page(..sheet,numbering:none,header:none,footer:none,background:mark,cover())
  if not meta.is_blind and has("approval"){
    if paper{page(..sheet,numbering:none,header:none,footer:none,background:none,[])}
    page(..sheet,numbering:none,header:none,footer:none,background:mark,s("approval"))
  }
  if not meta.is_blind and candidate!="" {
    if paper{page(..sheet,numbering:none,header:none,footer:none,background:none,[])}
    page(..sheet,numbering:none,header:none,footer:none,background:mark,{
      set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
      centered([國立東華大學],size:18pt,face:zh-kai)
      centered([NATIONAL DONG HWA UNIVERSITY],size:14pt,face:latin-serif)
      v(12pt)
      centered([學位論文原創性聲明書],size:16pt,face:zh-kai)
      centered([DECLARATION OF THESIS/DISSERTATION ORIGINALITY],size:12pt,face:latin-serif)
      v(12pt)
      par(justify: false, first-line-indent: 0pt, [學位論文題目：#title])
      parbreak()
      par(justify: false, first-line-indent: 0pt, [Thesis/Dissertation Title：#if m("title_en")!=""{m("title_en")}else if en{title}])
      v(8pt)
      [本人在此聲明，所呈交的學位論文是在指導教授#private("supervisor") 的指導下，由個人獨立研究所完成之最終版本。本人對論文內容負責，除了文中已經標註引用處的內容外，論文不包含任何其他人已經發表或撰寫過的研究成果。對本研究及學位論文做出重要貢獻的個人和組織，均已在文中以明確方式標明。]
      parbreak()
      [該論文內容如有違反學術道德或學術規範的行為，如造假、變造、抄襲、研究成果重複發表或未適當引註、以違法或不當手段影響論文審查、不當作者列名等，本人願意承擔由此而產生的法律責任和法律後果。]
      v(8pt)
      {
        set text(font:latin-serif,size:11pt)
        [I declare that the thesis/dissertation herein is the final version of my work, which is composed and accomplished individually under the guidance of my supervisor#if private("supervisor_en")!=""{[, #private("supervisor_en")]}. I am responsible for the contents of this thesis/dissertation: It contains no research result that was previously published or written by another person. Information derived from published and unpublished work of others has been acknowledged in the text, and a list of references is given. Any contribution made by other individual or organization is explicitly acknowledged in the thesis/dissertation.]
        parbreak()
        [If any research misconduct, including fabrication, falsification, or plagiarism in proposing, performing, or reviewing research, or in reporting research results, is discovered in my thesis/dissertation, I am willing to bear corresponding legal responsibilities and all the results therefrom.]
      }
      v(20pt)
      [聲明人 Declarant：#candidate #h(1fr)#line(length:42%,stroke:.5pt)]
      v(20pt)
      [日期 Date：(yyyy/mm/dd) #line(length:40%,stroke:.5pt)]
      v(1fr)
      text(size:9pt,[1140303修訂])
    })
  }
  let fronthead(t,listed:true)={
    show heading:it=>centered(it.body,size:18pt)
    heading(t,numbering:none,outlined:listed)
    v(12pt)
  }
  if has("acknowledgements") or has("abstract") or has("abstract-en") or chapters or has("symbols") {
    if paper{pagebreak(to:"odd",weak:true)}
    set page(..sheet,numbering:"I",number-align:center+bottom,footer:folio("I"),footer-descent:8mm,header:none,background:bg)
    counter(page).update(1)
    if not meta.is_blind and has("acknowledgements") {fronthead(if en{[Acknowledgements]}else{[謝誌]});s("acknowledgements");next()}
    if has("abstract"){
      fronthead([中文摘要])
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[關鍵詞：#meta.keywords_list.join("、")]}
      next()
    }
    if has("abstract-en"){
      fronthead([Abstract])
      {set text(font:latin-serif);s("abstract-en");if meta.keywords_en_list.len()>0{parbreak();[Keywords: #meta.keywords_en_list.join(", ")]}}
      next()
    }
    if chapters{
      fronthead(if en{[Table of Contents]}else{[目錄]},listed:false)
      show outline.entry:e=>{
        set text(font:face,size:12pt,weight:"regular")
        set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
        block(width:100%,above:if e.level==1{6pt}else{0pt},below:2pt,e)
      }
      outline(title:none,depth:3,indent:1em)
      next()
    }
    context {
      if query(figure.where(kind:image)).len()>0{fronthead(if en{[List of Figures]}else{[圖次]});outline(title:none,target:figure.where(kind:image));next()}
      if query(figure.where(kind:table)).len()>0{fronthead(if en{[List of Tables]}else{[表次]});outline(title:none,target:figure.where(kind:table));next()}
    }
    if has("symbols"){fronthead(if en{[Glossary]}else{[符號說明]});s("symbols");next()}
  }
  if work or has("bibliography") or has("appendix"){
    set page(..sheet,numbering:"1",footer:folio("1"),footer-descent:8mm,header:none,background:bg)
    counter(page).update(1)
    set heading(numbering:"1.1")
    show heading:set text(font:face,size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
    show heading:set block(width:100%,above:12pt,below:8pt,sticky:true)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:2):set text(size:14pt)
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]},numbering:"1",gap:6pt)
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]},numbering:"1",gap:6pt)
    show figure:set block(above:8pt,below:8pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:face,size:12pt)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
    show figure.where(kind:table):set figure.caption(position:top)
    set table(inset:4pt,align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)",number-align:right)
    let first=true
    for x in chunks{
      if x.func()==heading and x.at("depth",default:1)==1{if not first{next()};first=false}
      x
    }
    if has("bibliography"){
      next()
      fronthead(if en{[References]}else{[參考文獻]})
      render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
    }
    if has("appendix"){
      next()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[ #if en{[Appendix]}else{[附錄]} #numbering("A",n.first())]}else{numbering("A.1",..n)}})
      let ap=seq(s("appendix"))
      if not ap.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(if en{[Appendix]}else{[附錄]},numbering:none,outlined:true)}
      s("appendix")
    }
  }
}
