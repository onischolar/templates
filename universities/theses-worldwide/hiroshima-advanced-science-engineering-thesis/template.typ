#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "ja") == "en" { "abstract-en" } else { "abstract-ja" }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let ja=meta.lang_code!="en"
  let tr(a,b)=if ja {a} else {b}
  let doctor=g("degree",default:"master")=="doctor"
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none)
  let author=if named and names.len()>0 {names.first()} else {""}
  let c(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let sz=if doctor {12pt} else {tr(9.2pt,10pt)}
  let baseline=if doctor {23.3pt} else {15.9pt}
  let lead=baseline - sz
  set document(title:meta.title,author:if author!="" {(author,)} else {()})
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:tr(zh-serif,latin-serif),size:sz,lang:tr("ja","en"),region:tr("JP","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:sz,all:true),justify:true)
  if doctor {
    {
      set par(justify:false,first-line-indent:0pt,leading:10pt,spacing:0pt)
      v(88pt)
      c(text(size:20pt,meta.title))
      if g("translated_title")!="" {
        v(24pt)
        if ja {c(text(font:latin-serif,size:16pt,[(#g("translated_title"))]))}
        else {c(text(size:16pt,oni-passage("ja",[(#g("translated_title"))])))}
      }
      v(1fr)
      if g("date")!="" {c(text(size:16pt,g("date")))}
      v(34pt)
      if author!="" {c(text(size:16pt,author))}
      v(92pt)
    }
    next()
  } else {
    let cover(jp,t,name,advisor)={
      let content={
        set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:0pt)
        if jp {
          c(text(size:9.2pt,[広島大学大学院先進理工系科学研究科情報科学プログラム修士論文]))
        } else {
          text(size:10pt,[Master’s Thesis#linebreak()Informatics and Data Science Program, Graduate School of Advanced Science and Engineering,#linebreak()Hiroshima University])
        }
        v(68pt)
        c(text(size:if jp {22.9pt} else {20.7pt},t))
        v(92pt)
        c(text(size:16pt,if jp {[広島大学大学院先進理工系科学研究科#linebreak()情報科学プログラム]} else {[Informatics and Data Science Program#linebreak()Graduate School of Advanced Science and Engineering#linebreak()Hiroshima University]}))
        v(46pt)
        if named and g("student_id")!="" {c(text(size:16pt,g("student_id")));v(16pt)}
        if name!="" {c(text(size:16pt,name))}
        v(50pt)
        if named and advisor!="" {
          c(text(size:16pt,if jp {[指導教員 #advisor]} else {[Supervisor: #advisor]}))
        }
        v(1fr)
        if g("date")!="" {c(text(size:12pt,g("date")));v(15pt)}
        c(text(size:14pt,if jp {[広島大学]} else {[Hiroshima University]}))
        v(20pt)
      }
      if jp {oni-passage("ja",content)} else {text(font:latin-serif,lang:"en",region:"GB",content)}
    }
    if ja {
      cover(true,meta.title,author,g("advisor"))
      next()
      if g("translated_title")!="" {
        cover(false,g("translated_title"),if named {g("roman_name",default:author)} else {""},g("advisor_en",default:g("advisor")))
        next()
      }
    } else {
      if g("translated_title")!="" {
        cover(true,g("translated_title"),if named {g("japanese_name",default:author)} else {""},g("advisor"))
        next()
      }
      cover(false,meta.title,author,g("advisor_en",default:g("advisor")))
      next()
    }
  }
  let h(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  set heading(numbering:(..n)=>if n.pos().len()==1 {tr([第#(n.pos().first())章],[Chapter #n.pos().first()])} else {numbering("1.1",..n.pos())},supplement:tr([章],[Section]))
  show heading:set text(font:if doctor {tr(zh-serif,latin-serif)} else {tr(zh-sans,latin-sans)},size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1):set text(size:if doctor {20pt} else {tr(13.3pt,14.3pt)})
  show heading.where(level:2):set text(size:if doctor {16pt} else {tr(11.1pt,12pt)})
  show heading.where(level:3):set text(size:if doctor {14pt} else {sz})
  if doctor {
    counter(page).update(1)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")))
  }
  if has("abstract") {
    h(tr([要旨],[Abstract]),listed:false)
    s("abstract")
    next()
  }
  if has("abstract-en") {
    h([Abstract],listed:false)
    {set text(font:latin-serif,lang:"en",region:"GB");s("abstract-en")}
    next()
  }
  if has("abstract-ja") {
    h(oni-passage("ja",[要旨],kind:if doctor {"serif"} else {"sans"}),listed:false)
    oni-passage("ja",s("abstract-ja"))
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    h(tr([目次],[Contents]),listed:false)
    {
      set par(first-line-indent:0pt,justify:false)
      outline(title:none,depth:3,indent:1em)
    }
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(heading).update(0)
  let prefix=state("hiroshima-ase-prefix","")
  let num(n)=if doctor {
    let p=prefix.get()
    if p=="" {str(n)} else {p+"."+str(n)}
  } else {str(n)}
  let start(p)={
    prefix.update(p)
    if doctor {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
  }
  show figure.where(kind:image):set figure(supplement:if doctor {[Fig.]} else {tr([図],[Figure])},numbering:num)
  show figure.where(kind:table):set figure(supplement:if doctor {[Table]} else {tr([表],[Table])},numbering:num)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:if doctor {12pt} else {tr(8.3pt,9pt)})
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(center,cap))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#num(n))],supplement:tr([式],[Equation]))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  {
    show heading.where(level:1): it=>context {
      next()
      start(str(counter(heading).get().first()))
      it
    }
    s("body")
  }
  if named and has("acknowledgements") {
    next()
    h(tr([謝辞],[Acknowledgements]))
    s("acknowledgements")
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h(tr([参考文献],[References]))
    render-bib(s("bibliography"),size:sz,leading:lead,hanging-indent:14pt)
  }
  if has("appendix") {
    next()
    h(tr([付録],[Appendix]))
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:tr([付録],[Appendix]))
      show heading.where(level:1):it=>context {
        start(numbering("A",counter(heading).get().first()))
        it
      }
      s("appendix")
    }
  }
}
