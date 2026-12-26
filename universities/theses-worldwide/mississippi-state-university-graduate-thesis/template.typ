#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let student=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let title=m("title")
  let genre=m("genre",d:"Dissertation")
  let degree=if has(m("degree")){m("degree")}else if genre=="Thesis"{"Master of Science"}else{"Doctor of Philosophy"}
  let major=m("major")
  let department=m("department")
  let date=m("graduation_date")
  let month=m("graduation_month")
  let supervisor=if named{m("major_professor")}else{""}
  let committee=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let director=if named{m("director")}else{""}
  let layout=m("layout",d:"Numbered sections")
  let numbered=layout=="Numbered sections"
  let apa=layout=="APA"
  let caption-center=not apa and m("caption_style",d:"Block")=="Centered"
  let chapter-num=if m("chapter_numerals",d:"I, II, III")=="1, 2, 3"{"1"}else{"I"}
  let by-chapter=numbered or (not apa and m("illustration_numbers",d:"By chapter")=="By chapter")
  let tables-by-chapter=by-chapter or apa
  let indent=if m("indent",d:"0.5 inches")=="0.25 inches"{.25in}else{.5in}
  let fontset=if m("typeface",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let just=m("alignment",d:"Left")=="Justified"
  let single=1.8pt
  let lead=15.6pt
  let appendix-mode=state("msu-appendix",false)
  let fig-num(n,kind:image)={
    let ch=calc.max(1,counter(heading).get().first())
    let chapterwise=if kind==table{tables-by-chapter}else{by-chapter}
    if appendix-mode.get() and (chapterwise or apa){numbering("A.1",ch,n)}
    else if chapterwise{numbering("1.1",ch,n)}
    else{str(n)}
  }
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:lead),align(if caption-center{center}else{left},[Table #fig-num(counter(figure.where(kind:table)).get().first(),kind:table) (continued)]))
  })
  show: oni-figures
  set document(title:if has(title){title}else{genre},author:if has(student){(student,)}else{()})
  set text(font:fontset,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:indent,all:true),justify:just)
  show link:set text(fill:black)
  let fresh()=pagebreak(weak:true)
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let lev(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let full=("abstract","dedication","acknowledgements","symbols","abbreviations","body","endnotes","bibliography","appendix").any(k=>has(s(k)))
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let chapter-head(x)={
    set text(size:12pt,weight:"regular",top-edge:1em,bottom-edge:0pt)
    v(72pt)
    align(center,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      x
    })
    v(lead)
  }
  align(bottom+center,{
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    if has(title){
      {
        set par(leading:lead,spacing:lead)
        title
      }
      v(72pt)
    }
    if has(student){[By];v(lead);student;v(41.4pt)}
    if has(supervisor) or committee.len()>0 or has(director){
      [Approved by:]
      v(lead)
      if has(supervisor){[#supervisor (Major Professor)];linebreak()}
      if has(director){[#director (Dissertation Director)];linebreak()}
      committee.join(linebreak())
      v(55.2pt)
    }
    [A #genre]
    linebreak()
    [Submitted to the Faculty of]
    linebreak()
    [Mississippi State University]
    linebreak()
    [in Partial Fulfillment of the Requirements]
    linebreak()
    [for the Degree of #degree]
    if has(major){linebreak();[in #major]}
    if has(department){linebreak();[in the #department]}
    v(41.4pt)
    [Mississippi State, Mississippi]
    if has(month){v(lead);month}
  })
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true,supplement:[Front matter])
    show heading:set text(weight:"regular",size:12pt)
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show heading:set block(above:0pt,below:27.6pt,sticky:true)
    chapter-head(heading(x))
  }
  if full{
    fresh()
    if named and m("copyright",d:false) and has(student){
      align(horizon+center,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        [Copyright by]
        linebreak()
        student
        let yy=month.split(" ").last()
        if has(yy){linebreak();yy}
      })
      fresh()
    }
    if has(s("abstract")){
      let field(k,value)=if has(value){
        block(width:100%,below:lead,sticky:false,{
          set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
          grid(columns:(auto,1fr),column-gutter:3pt,align:left+top,[#k:],value)
        })
      }
      field("Name",student)
      field("Date of Degree",date)
      field("Institution",[Mississippi State University])
      field("Major Field",major)
      field("Major Professor",supervisor)
      field("Dissertation Director",director)
      field("Title of Study",title)
      context{
        let q=query(<msu-doc-end>)
        if q.len()>0{field("Pages of Study",str(counter(page).at(q.first().location()).first()))}
      }
      {
        set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
        [Candidate for the Degree of #degree]
      }
      v(13.8pt)
      s("abstract")
      if has(m("keywords",d:())){
        v(27.6pt)
        set par(first-line-indent:0pt,leading:single,spacing:single)
        [Key words: #m("keywords")]
      }
      fresh()
    }
    set page(numbering:"i",margin:(top:1in,left:1in,right:1in,bottom:90pt),footer:folio("i"),footer-descent:3.5pt)
    counter(page).update(2)
    fresh()
    for (k,x) in (("dedication",[DEDICATION]),("acknowledgements",[ACKNOWLEDGEMENTS])){
      if named and has(s(k)){front-title(x);s(k);fresh()}
    }
    let outline-style(x)={
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      show outline.entry:it=>{
        let cap=it.element.func()==heading and it.element.supplement in ([Chapter],[Appendix])
        let pref=if cap{[#it.prefix().]}else{it.prefix()}
        let title=if cap{upper(it.body())}else{it.body()}
        block(above:if it.level==1{12pt}else{0pt},below:0pt,
          link(it.element.location(),it.indented(pref,[#title #box(width:1fr,repeat([.],gap:.15em)) #it.page()])))
      }
      x
    }
    if m("contents",d:true) and (seq(s("body")).any(x=>lev(x)>0) or ("bibliography","appendix","endnotes").any(k=>has(s(k)))){
      front-title([TABLE OF CONTENTS],listed:false)
      outline-style({
        context{
          let pre=heading.where(outlined:true,supplement:[Front matter])
          let chapters=selector(heading.where(outlined:true,supplement:[Chapter])).or(heading.where(outlined:true,supplement:[Section]))
          let back=heading.where(outlined:true,supplement:[End matter])
          let apps=selector(heading.where(outlined:true,supplement:[Appendix])).or(heading.where(outlined:true,supplement:[Appendix section]))
          if query(pre).len()>0{outline(title:none,target:pre,indent:.25in)}
          if query(chapters).len()>0{
            block(above:12pt,below:6pt,[CHAPTER])
            outline(title:none,target:chapters,indent:.25in)
          }
          if query(back).len()>0{outline(title:none,target:back,indent:.25in)}
          if query(apps).len()>0{
            block(above:12pt,below:6pt,[APPENDIX])
            outline(title:none,target:apps,indent:.25in)
          }
        }
      })
      fresh()
    }
    context{
      for (kind,x) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
        if query(figure.where(kind:kind,outlined:true)).len()>0{
          front-title(x)
          outline-style(outline(title:none,target:figure.where(kind:kind,outlined:true),indent:18pt))
          fresh()
        }
      }
    }
    for (k,x) in (("symbols",[LIST OF SYMBOLS]),("abbreviations",[LIST OF ABBREVIATIONS])){
      if has(s(k)){front-title(x);s(k);fresh()}
    }
    if ("body","endnotes","bibliography","appendix").any(k=>has(s(k))){
      set page(numbering:"1",footer:folio("1"))
      counter(page).update(1)
      fresh()
      set heading(numbering:none,outlined:true,supplement:[Section])
      show heading.where(level:1):h=>chapter-head({
        [CHAPTER #numbering(chapter-num,counter(heading).at(h.location()).first())]
        linebreak()
        upper(h.body)
      })

      let standard-levels=selector(heading.where(level:2)).or(heading.where(level:3)).or(heading.where(level:4))
      let section-levels=if apa{standard-levels}else{standard-levels.or(heading.where(level:5)).or(heading.where(level:6))}
      show section-levels:set text(size:12pt,weight:"bold")
      show section-levels:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show section-levels:set block(above:29.4pt,below:lead,sticky:true)
      show heading.where(level:2):set align(if not numbered{center}else{left})
      show heading.where(level:3):set align(left)
      show heading.where(level:4):set align(if not numbered and not apa{center}else{left})
      show heading.where(level:4):set text(style:if not numbered{"italic"}else{"normal"})
      show figure:set block(above:29.4pt,below:29.4pt)
      set figure(numbering:n=>fig-num(n),gap:lead)
      show figure.where(kind:table):set figure(numbering:n=>fig-num(n,kind:table))
      set math.equation(numbering:n=>[(#fig-num(n))])
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
        set text(size:12pt)
        set par(first-line-indent:0pt,leading:if apa and c.kind==table{lead}else{single},spacing:single,justify:false)
        let tag=if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering)]}
        if apa{
          align(left,{
            strong(tag)
            v(lead)
            emph(c.body)
          })
        }else if caption-center{
          align(center,{tag;v(lead);c.body})
        }else{
          grid(columns:(auto,1fr),column-gutter:12pt,align:left+top,tag,c.body)
        }
      })
      set table(align:left+top,inset:(x:4pt,y:3pt))
      show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
      show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      let reset(app:false)={
        if tables-by-chapter or (app and apa){counter(figure.where(kind:table)).update(0)}
        if by-chapter or (app and apa){
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
        }
      }
      let body=seq(s("body"))
      counter(heading).update(0)
      let styled={
        for item in body{
          let d=lev(item)
          if d==1{
            fresh()
            reset()
            set heading(numbering:chapter-num,supplement:[Chapter])
            item
          }else if d>1 and numbered{
            set heading(numbering:(..ns)=>numbering("1.1",..ns.pos()),supplement:[Section])
            item
          }else{item}
        }
      }
      if apa{
        show heading.where(level:5):it=>strong[#it.body. ]
        show heading.where(level:6):it=>strong(emph[#it.body. ])
        oni-run-in-headings(styled,levels:(5,6))
      }else{
        show heading.where(level:5):set text(style:if not numbered{"italic"}else{"normal"})
        show heading.where(level:6):set text(weight:"bold")
        styled
      }
      if has(s("endnotes")){
        fresh()
        {
          set heading(numbering:none,outlined:true,supplement:[End matter])
          show heading.where(level:1):h=>chapter-head(upper(h.body))
          heading([NOTES])
        }
        s("endnotes")
      }
      if has(s("bibliography")){
        fresh()
        {
          set heading(numbering:none,outlined:true,supplement:[End matter])
          show heading.where(level:1):h=>chapter-head(upper(h.body))
          heading([REFERENCES])
        }
        render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:lead,hanging-indent:.5in)
      }
      if has(s("appendix")){
        fresh()
        appendix-mode.update(true)
        counter(heading).update(0)
        let app=seq(s("appendix"))
        let divider(h)={
          set text(size:12pt,weight:"regular",top-edge:1em,bottom-edge:0pt)
          align(horizon+center,{
            set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
            [APPENDIX #numbering("A",counter(heading).at(h.location()).first())]
            linebreak()
            upper(h.body)
          })
          fresh()
        }
        if not app.any(x=>lev(x)==1){
          {
            set heading(numbering:"A",supplement:[Appendix])
            show heading.where(level:1):divider
            heading([Supplementary material])
          }
          reset(app:true)
        }
        let app-styled={
          for item in app{
            let d=lev(item)
            if d==1{
              fresh()
              reset(app:true)
              set heading(numbering:"A",supplement:[Appendix])
              show heading.where(level:1):divider
              item
            }else if d>1 and numbered{
              set heading(numbering:"A.1",supplement:[Appendix section])
              item
            }else if d>1{
              set heading(numbering:none,supplement:[Appendix section])
              item
            }else{item}
          }
        }
        if apa{
          show heading.where(level:5):it=>strong[#it.body. ]
          show heading.where(level:6):it=>strong(emph[#it.body. ])
          oni-run-in-headings(app-styled,levels:(5,6))
        }else{app-styled}
      }
      [#metadata(none)<msu-doc-end>]
    }
  }
}
