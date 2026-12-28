#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:4pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let has(x)=x not in ("",none,[],[ ])
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if has(x){x}else{default}
  }
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=get("degree_type",default:"doctoral")=="doctoral"
  let kind=if doctor{"Dissertation"}else{"Thesis"}
  let chair=if named{get("chair")}else{""}
  let advisor=if named{get("advisor",default:chair)}else{""}
  let members=if named{get("members").split(regex(";\\s*")).filter(has)}else{()}
  let committee=(if has(chair){(chair,)}else{()})+members
  let admin=get("output_mode",default:"etd")=="administrative"
  let font-option=get("font_size",default:"auto")
  let size=if font-option=="auto"{if committee.len()>5{10pt}else{12pt}}else{int(font-option)*1pt}
  let single=.15*size
  let double=1.3*size
  let leading=if get("spacing",default:"double")=="single"{single}else if get("spacing",default:"double")=="one-half"{.725*size}else{double}
  let chapter-fig=get("figure_numbering",default:"chapter")=="chapter"
  let b=src("bibliography")
  let bib=has(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let body-exists=("body","introduction","conclusion","endnotes","appendix").any(present) or bib
  let front-exists=("dedication","acknowledgements","preface","abbreviations","symbols","glossary").any(present)
  let copyright=get("copyright",default:"no")=="yes" and named and has(author)
  let jump()=pagebreak(weak:true)
  let folio(f)=context align(center,counter(page).display(f))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:size,fill:black,lang:meta.at("lang",default:"en-US").split("-").first(),top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:1in,numbering:none,footer:none)
  let lineblock(c)=block(width:100%,above:0pt,below:0pt,c)
  align(center,{
    set par(leading:single,spacing:single,first-line-indent:0pt)
    if has(meta.title){lineblock(meta.title)}
    if has(author){
      v(2*size+3*single)
      lineblock([By])
      v(2*size+3*single)
      lineblock(author)
      v(2*size+3*single)
    }else{v(double)}
    lineblock(kind)
    v(double)
    lineblock([Submitted to the Faculty of the])
    v(double)
    lineblock([Graduate School of Vanderbilt University])
    v(double)
    lineblock([in partial fulfillment of the requirements])
    v(double)
    lineblock([for the degree of])
    if has(get("degree")){v(double);lineblock(strong(upper(get("degree"))))}
    if has(get("program")){
      v(double)
      lineblock([in])
      v(double)
      lineblock(get("program"))
    }
    if has(get("graduation")){v(double);lineblock(get("graduation"))}
    v(double)
    lineblock([Nashville, Tennessee])
    if committee.len()>0{
      v(if committee.len()>5{double}else{2*double+size})
      if admin{
        grid(columns:(1fr,1.5in),column-gutter:24pt,align:left,[Approved:],[Date:])
        for m in committee{
          v(size)
          grid(columns:(1fr,1.5in),column-gutter:24pt,align:left,line(length:100%,stroke:.6pt),line(length:100%,stroke:.6pt),m,[])
        }
      }else{
        lineblock([Approved:])
        v(double+size)
        for m in committee{lineblock(m);v(double)}
      }
    }
  })
  if admin{
    if present("abstract"){
      jump()
      set text(size:12pt)
      set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      if has(get("program")){align(right,lineblock(upper(get("program"))))}
      v(30pt)
      if has(meta.title){align(center,lineblock(meta.title))}
      v(27.6pt)
      if has(author){align(center,lineblock(author))}
      v(27.6pt)
      if has(advisor){align(center,lineblock([#kind under the direction of Professor #advisor]))}
      v(15.6pt)
      {
        set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:24pt,all:true))
        src("abstract")
      }
      if has(advisor){
        v(1fr)
        grid(columns:(auto,1fr,auto,1.2in),column-gutter:6pt,align:left+bottom,
          [Approved],line(length:100%,stroke:.6pt),[Date],line(length:100%,stroke:.6pt),
          [],advisor,[],[])
        v(28pt)
      }
    }
  }else if body-exists or front-exists or copyright{
    set page(numbering:"i",footer:folio("i"),footer-descent:18pt)
    counter(page).update(2)
    jump()
    show heading:set text(size:size,weight:"bold")
    show heading.where(numbering:none):it=>block(width:100%,above:0pt,below:2*leading+size,sticky:true,align(center,it))
    let title(c,listed:false)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
    let front(k,c)=if present(k){title(c);src(k);jump()}
    if copyright{
      v(210pt)
      align(center,{
        set par(leading:single,spacing:single)
        [Copyright © #get("graduation").split(" ").last() #author]
        parbreak()
        [All Rights Reserved]
      })
      jump()
    }
    if named and present("dedication"){align(center+horizon,src("dedication"));jump()}
    if named{front("acknowledgements",[ACKNOWLEDGMENTS]);front("preface",[PREFACE])}
    let lists(sel,depth:5)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      outline(title:none,target:sel,depth:depth,indent:18pt)
    }
    if body-exists{
      title([TABLE OF CONTENTS])
      align(right,[Page])
      lists(heading.where(outlined:true))
      jump()
    }
    let list(c,sel,kind)=context if query(sel).len()>0{
      title(c,listed:true)
      grid(columns:(1fr,1fr),align:(left,right),kind,[Page])
      lists(sel)
      jump()
    }
    list([LIST OF TABLES],figure.where(kind:table,outlined:true),[Table])
    list([LIST OF FIGURES],figure.where(kind:image,outlined:true),[Figure])
    front("abbreviations",[LIST OF ABBREVIATIONS])
    front("symbols",[LIST OF SYMBOLS])
    front("glossary",[GLOSSARY])
    if body-exists{
      set page(numbering:"1",footer:folio("1"),footer-descent:18pt)
      counter(page).update(1)
      jump()
      set par(spacing:leading+size*.5)
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(gap:8pt)
      show figure.where(kind:table):set figure.caption(position:if get("table_caption_position",default:"bottom")=="top"{top}else{bottom})
      show figure:set block(above:2*leading+size,below:2*leading+size)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table and get("table_caption_position",default:"bottom")=="top",align(center,{
        set par(leading:single,spacing:single)
        it
      }))
      show footnote.entry:it=>{
        set par(leading:single,spacing:single)
        it
      }
      show quote.where(block:true):it=>pad(left:36pt,{
        set par(leading:single,spacing:single)
        it
      })
      let chapters(c)=for x in seq(c){if major(x){jump()};x}
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading:it=>block(width:100%,above:if it.level==1{0pt}else{2*leading+size},below:if it.level==1{2*leading+size}else{leading},sticky:true,{
        if it.level==1 and it.numbering=="1.1"{
          align(center,context {
            [CHAPTER #counter(heading).display(it.numbering)]
            v(leading+size)
            it.body
          })
        }else{
          align(if it.level==1{center}else{left},it)
        }
      })
      show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#calc.max(1,counter(heading).get().first()).#n]}else{"1"})
      show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#calc.max(1,counter(heading).get().first()).#n]}else{"1"})
      set math.equation(numbering:if chapter-fig{n=>[(#calc.max(1,counter(heading).get().first()).#n)]}else{"(1)"})
      show heading.where(level:1):it=>{
        if it.numbering!=none and chapter-fig{
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
        }
        it
      }
      counter(heading).update(0)
      let intro=get("introduction_type",default:"chapter")=="standalone"
      if present("introduction"){
        if intro{
          set heading(numbering:none,supplement:[Section])
          show heading.where(level:1):set heading(numbering:none,supplement:[Section])
          if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
          src("introduction")
        }else{
          if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
          src("introduction")
        }
        jump()
      }
      if present("body"){chapters(src("body"))}
      if present("conclusion"){
        jump()
        if not seq(src("conclusion")).any(major){heading(level:1)[Conclusion]}
        src("conclusion")
      }
      if present("endnotes"){jump();title([Endnotes],listed:true);src("endnotes")}
      if bib{
        jump()
        title([References],listed:true)
        render-bib(b,size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if present("appendix"){
        jump()
        counter(heading).update(0)
        set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())],supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n]}else{"1"})
        show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n]}else{"1"})
        set math.equation(numbering:if chapter-fig{n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)]}else{"(1)"})
        if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(src("appendix"))
      }
    }
  }

  if (not admin) and ("abstract",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text("The abstract is a separate administrative document at Vanderbilt and is not included in the bound thesis. Choose Administrative file in Output mode to export the signed title page and abstract."))
  }
}
