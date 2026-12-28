#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x in (none,""){d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let present(x)=x not in (none,"",[],[ ],())
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(present)}
  let awards=(phd:"Doctor of Philosophy",dma:"Doctor of Musical Arts",ms:"Master of Science",ma:"Master of Arts",mfa:"Master of Fine Arts",otherdoctoral:m("award_title",d:"Doctoral Degree"),othermasters:m("award_title",d:"Master’s Degree"))
  let award=awards.at(m("degree",d:"phd"),default:"Doctor of Philosophy")
  let doctoral=m("degree",d:"phd") in ("phd","dma","otherdoctoral")
  let work=if doctoral{"dissertation"}else{"thesis"}
  let fs=if m("typeface",d:"serif")=="sans"{10pt}else{12pt}
  let lead=fs*1.3
  let family=if m("typeface",d:"serif")=="sans"{("Arial",)+latin-sans}else{latin-serif}
  let indent=m("paragraph_style",d:"spaced")=="indented"
  let members=if meta.is_blind{()}else{(m("committee_chair"),)+str(m("committee_members")).split("\n")}.filter(present)
  let has-ms=present(s("facing-figure")) or present(s("body")) or present(s("abstract")) or present(s("bibliography")) or present(s("appendix")) or present(s("acknowledgements")) or present(s("dedication")) or present(s("supplemental-files")) or present(s("endnotes")) or present(s("abbreviations")) or present(s("publication-contribution"))
  let jump()=pagebreak(weak:true)
  let folio(fmt,dx)=context align(center,move(dx:dx,counter(page).display(fmt)))

  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set page(paper:"us-letter",margin:(left:1.5in,right:1.25in,y:1.25in),numbering:none)
  set text(font:family,size:fs,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,justify:false,first-line-indent:if indent{(amount:.5in,all:true)}else{0pt})
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"bold")
  let front(title,body,listed:true,centered:false)={
    jump()
    set heading(numbering:none,outlined:listed)
    if centered{align(center,heading(title))}else{heading(title)}
    body
  }
  {
    set text(font:latin-serif,size:12pt,weight:"regular")
    set par(leading:1.68pt,spacing:1.68pt,first-line-indent:0pt,justify:false)
    let gap=13.68pt
    align(center,{
      v(if doctoral{30.96pt}else{23.28pt})
      [UNIVERSITY OF CALIFORNIA]
      if not doctoral{v(13.92pt)}else{linebreak()}
      [SANTA CRUZ]
      v(if doctoral{gap}else{26.88pt})
      if present(m("title")){strong(upper(m("title")))}
      if present(m("subtitle")){linebreak();strong(upper(m("subtitle")))}
      v(gap)
      [A #work submitted in partial satisfaction]
      linebreak()
      [of the requirements for the degree of]
      v(gap)
      upper(award)
      v(gap)
      [in]
      v(gap)
      if present(m("department")){upper(m("department"))}
      if present(m("emphasis")){linebreak();[with an emphasis in #upper(m("emphasis"))]}
      v(gap)
      [by]
      v(gap)
      if names.len()>0{strong(names.join(", "))}
      v(gap)
      if present(m("submission_date")){m("submission_date")}
    })
    if not meta.is_blind and names.len()>0{
      if members.len()>0{
      v(if doctoral{27.6pt}else{41.28pt})
      align(right,block(width:if doctoral{56.5%}else{51.2%},{
        set align(left)
        [The #upper(work.at(0))#work.slice(1) of #names.join(", ")]
        linebreak()
        [is approved:]
        for member in members{
          v(if members.len()>3{max(5pt,47.84pt/(members.len()-1))}else{23.92pt})
          line(length:100%,stroke:.5pt)
          v(2pt)
          member
        }
      }))
      }
      v(1fr)
      align(left,block(width:52%,{
        set align(left)
        line(length:100%,stroke:.5pt)
        v(2pt)
        m("dean",d:"Donald Smith")
        linebreak()
        if m("dean_role",d:"Interim Vice Provost and Dean of Graduate Studies")=="Interim Vice Provost and Dean of Graduate Studies"{
          [Interim Vice Provost and]
          linebreak()
          [Dean of Graduate Studies]
        }else{m("dean_role")}
      }))
      v(if doctoral{5pt}else{26.36pt})
    }
  }
  if has-ms{
    pagebreak()
    if not meta.is_blind and (m("copyright_mode",d:"blank")=="notice" or present(s("copyright"))){
      align(center,{
        set text(font:latin-serif,size:12pt)
        set par(leading:12pt,spacing:12pt,first-line-indent:0pt)
        v(173pt)
        if present(s("copyright")){s("copyright")}
        else if present(m("copyright_text")){m("copyright_text")}
        else if present(m("copyright_year")) and names.len()>0{
          [Copyright ©]
          linebreak()
          [by #names.join(", ")]
          linebreak()
          m("copyright_year")
        }
      })
    }
    pagebreak()
  }
  set page(numbering:"i",number-align:bottom+center,footer-descent:16pt,footer:folio("i",-9pt))
  counter(page).update(3)
  {
    if has-ms{
      front([Table of Contents],{
        set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
        outline(title:none,target:heading.where(outlined:true),indent:1.4em)
      },listed:false)
    }
    context for (kind,title) in ((image,[List of Figures]),(table,[List of Tables])){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        front(title,{
          set par(leading:3pt,spacing:5pt,first-line-indent:0pt)
          outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
        })
      }
    }
    if present(s("abstract")){
      front([Abstract],{
        align(center,{
          if present(m("title")){m("title")}
          if present(m("subtitle")){linebreak();m("subtitle")}
          if names.len()>0{parbreak();names.join(", ")}
        })
        parbreak()
        s("abstract")
      },centered:true)
    }
    if not meta.is_blind and present(s("dedication")){front([Dedication],s("dedication"))}
    if not meta.is_blind and (present(s("acknowledgements")) or present(s("publication-contribution"))){
      front([Acknowledgments],{
        if present(s("acknowledgements")){s("acknowledgements")}
        if present(s("publication-contribution")){parbreak();s("publication-contribution")}
      })
    }
    if present(s("abbreviations")){front([List of Abbreviations],s("abbreviations"))}
    if has-ms{
      jump()
      counter(page).update(1)
      set page(numbering:"1",number-align:bottom+center,footer-descent:16pt,footer:folio("1",-9pt))
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first():]}else{numbering("1.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[])
      let items(c)=if c.has("children"){c.children}else{(c,)}
      let major(c)=c.func()==heading and c.fields().at("depth",default:1)==1
      let output(c)={
        for x in items(c){
          if major(x){jump()}
          x
        }
      }
      set figure(gap:6pt)
      show figure.where(kind:table):set figure(numbering:"1")
      show figure.where(kind:image):set figure(numbering:"1")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
      show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
      set math.equation(numbering:"(1)")
      show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:1.8pt,spacing:5pt,first-line-indent:0pt)
      if present(s("body")){output(s("body"))}
      if present(s("facing-figure")){
        if m("facing_figure_mode",d:"none")=="provided" and present(m("facing_figure_label")){
          let lbl=label(m("facing_figure_label"))
          context {
            let targets=query(lbl).filter(x=>x.func()==figure)
            if targets.len()==1 and targets.first().caption!=none{
              let f=targets.first()
              jump()
              set page(margin:(left:1.25in,right:1.5in,y:1.25in),footer:folio("1",9pt))
              align(center+horizon,{
                set par(leading:fs*.15,spacing:fs*.15,first-line-indent:0pt,justify:false)
                let n=counter(figure.where(kind:image)).at(f.location()).first(default:1)
                link(f.location(),[Figure #n: #f.caption.body])
              })
              jump()
            }
          }
          jump()
          {
            show figure.caption:it=>context {
              let targets=query(lbl).filter(x=>x.func()==figure)
              if targets.len()==1 and targets.first().caption!=none and it.body==targets.first().caption.body{none}else{it}
            }
            align(center+horizon,s("facing-figure"))
          }
          jump()
        }else{s("facing-figure")}
      }

      if present(s("endnotes")){front([Endnotes],s("endnotes"))}
      if present(s("appendix")){
        jump()
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(default:1),n))
        set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(default:1),n))])
        output(s("appendix"))
      }
      if present(s("supplemental-files")){front([List of Supplemental Files],s("supplemental-files"))}
      if present(s("bibliography")){
        jump()
        heading(numbering:none,[Bibliography])
        render-bib(s("bibliography"),size:fs,leading:fs*.15,entry-spacing:lead,hanging-indent:.5in)
      }
    }
  }
}
