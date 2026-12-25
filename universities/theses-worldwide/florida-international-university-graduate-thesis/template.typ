#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (Continued)]))
  })
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],[ ])
  let present(k)=has(src(k))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let split(k)=if named{get(k).split(regex("\\s*;\\s*")).filter(has)}else{()}
  let advisors=split("major_professors")
  let members=split("committee").filter(x=>x not in advisors)
  let degree-type=get("degree_type",default:"phd")
  let doctoral=degree-type in ("phd","edd","dba")
  let word=if doctoral{"dissertation"}else{"thesis"}
  let degree=(
    phd:"Doctor of Philosophy",
    edd:"Doctor of Education",
    dba:"Doctorate in Business Administration",
    music:"Master of Music",
    masters:get("master_degree",default:"Master of Science")
  ).at(degree-type,default:"Doctor of Philosophy")
  let major-name=get("major")
  let year=get("year")
  let school=get("school")
  let dean=get("school_dean")
  let defense=get("defense_date")
  let ugs=get("ugs_dean")
  let committee=named and has(author) and has(meta.title) and (advisors.len()+members.len()>0 or has(dean) or has(ugs))
  let copyright=named and get("copyright")=="on" and has(author) and has(year)
  let bib=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let substantial=("dedication","acknowledgements","ai-disclosure","abstract","symbols","abbreviations","glossary","plates","preface","introduction","body","conclusion","appendix","biography","publications").any(present) or bib or committee or copyright
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let size=int(get("font_size",default:"12"))*1pt
  let font=if get("font",default:"times")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let single=0.15*size
  let line=2.3*size
  let leading=line - size
  let margins=(left:1.5in,right:1in,top:1in,bottom:1.25in)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:font,size:size,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let double(c)={
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    c
  }
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
    align(center,double({
      [FLORIDA INTERNATIONAL UNIVERSITY]
      linebreak()
      [Miami, Florida]
      if has(meta.title){
        v(4*line - size - leading)
        upper(meta.title)
      }
      v(3*line - size - leading)
      [A #word submitted in partial fulfillment of]
      linebreak()
      [the requirements for the degree of]
      linebreak()
      upper(degree)
      if degree-type not in ("dba","music") and has(major-name){
        linebreak()
        [in]
        linebreak()
        upper(major-name)
      }
      if has(author){
        linebreak()
        [by]
        linebreak()
        author
      }
      if has(year){v(3*line - size - leading);year}
    }))
  })
  show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    set text(size:size,weight:"regular")
    align(if it.level==1{center}else{left},it)
  })
  let heading-title(t,listed:false)=heading(level:1,numbering:none,outlined:listed,t)
  let centered-front(t,c,center-text:false)={
    let material={
      heading-title(t)
      if center-text{align(center,double(c))}else{c}
    }
    context if measure(material,width:6in).height <= (11in - margins.top - margins.bottom)/2{
      v(1fr)
      material
      v(1fr)
    }else{material}
    next()
  }
  let front-list(t,header,sel)=context if query(sel).len()>=5{
    heading-title(t)
    double(grid(columns:(1fr,auto),header,[PAGE]))
    set par(leading:single,spacing:single,first-line-indent:0pt)
    show outline.entry:set block(above:leading)
    outline(title:none,target:sel)
    next()
  }
  let front(k,t)=if present(k){heading-title(t);src(k);next()}
  if substantial{
    set page(numbering:"i",number-align:center+bottom,footer:auto,footer-descent:40pt)
    counter(page).update(2)
    next()
    if committee{
      compact({
        if has(dean){[To: Dean #dean]}
        if has(school){linebreak();pad(left:27pt,school)}
        v(line - size - single)
        [This #word, written by #author, and entitled #meta.title, having been approved in respect to style and intellectual content, is referred to you for judgment.]
        v(line - size - single)
        [We have read this #word and recommend that it be approved.]
        v(1.5*line)
        align(right,double({
          for (i,m) in (members+advisors).enumerate(){
            if i>0{linebreak()}
            if i < members.len(){[#m, Committee Member]}else{[#m, #if advisors.len()>1{"Co-Major Professor"}else{"Major Professor"}]}
          }
        }))
        if has(defense){v(1.5*line);[Date of Defense: #defense]}
        v(line - size - single)
        [The #word of #author is approved.]
        v(2*line)
        if has(dean) or has(school){
          align(right,{
            if has(dean){[Dean #dean]}
            if has(school){linebreak();school}
          })
        }
        if has(ugs){
          v(2*(line - size - single))
          align(right,{
            ugs
            linebreak()
            [Senior Vice President for Research and Economic Development]
            linebreak()
            [and Dean of the University Graduate School]
          })
        }
        if has(year){v(1fr);align(center,[Florida International University, #year]);v(single+size)}
      })
      next()
    }
    if copyright{
      v(1fr)
      align(center,double({
        [© Copyright #year by #author]
        linebreak()
        [All rights reserved.]
      }))
      v(1fr)
      next()
    }
    if named{
      if present("dedication"){centered-front([DEDICATION],src("dedication"),center-text:true)}
      if present("acknowledgements") or present("ai-disclosure"){
        centered-front([ACKNOWLEDGMENTS],{
          src("acknowledgements")
          if present("ai-disclosure"){parbreak();src("ai-disclosure")}
        })
      }
    }
    if present("abstract"){
      heading-title(upper("Abstract of the "+word))
      align(center,double({
        if has(meta.title){upper(meta.title);linebreak()}
        if has(author){[by];linebreak();author;linebreak()}
        [Florida International University#if has(year){[, #year]}]
        linebreak()
        [Miami, Florida]
        for a in advisors{
          linebreak()
          [Professor #a, #if advisors.len()>1{"Co-Major Professor"}else{"Major Professor"}]
        }
      }))
      src("abstract")
      next()
    }
    if ("preface","introduction","body","conclusion","appendix","biography","publications").any(present) or bib{
      heading-title([TABLE OF CONTENTS])
      double(grid(columns:(1fr,auto),[CHAPTER],[PAGE]))
      {
        set par(leading:single,spacing:single,first-line-indent:0pt)
        show outline.entry.where(level:1):set block(above:leading)
        outline(title:none,target:heading.where(outlined:true),depth:5,indent:36pt)
      }
      next()
    }
    front-list([LIST OF TABLES],[TABLE],figure.where(kind:table,outlined:true))
    front-list([LIST OF FIGURES],[FIGURE],figure.where(kind:image,outlined:true))
    front("symbols",[LIST OF SYMBOLS])
    front("abbreviations",[ABBREVIATIONS AND ACRONYMS])
    front("glossary",[GLOSSARY])
    front("plates",[LIST OF PLATES])
    set page(numbering:"1")
    counter(page).update(1)
    next()
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    show quote.where(block:true):it=>compact(it)
    show footnote.entry:it=>compact(it)
    set figure(gap:7pt)
    show figure:set block(above:leading,below:leading)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,compact(it)))
    let chapters(c)=for x in seq(c){
      if major(x){next()}
      x
    }
    set heading(numbering:(..n)=>if n.pos().len()==1{numbering("I.",..n.pos())}else{numbering("I.1",..n.pos())},supplement:[Chapter])
    show heading.where(level:2):set text(weight:"regular")
    counter(heading).update(0)
    if present("preface"){
      heading-title([PREFACE],listed:true)
      src("preface")
      next()
    }
    if present("introduction"){
      if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
      src("introduction")
      next()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      next()
      if not seq(src("conclusion")).any(major){heading(level:1)[Conclusion]}
      src("conclusion")
    }
    if bib{
      next()
      heading-title(upper(get("refs_title",default:"List of References")),listed:true)
      render-bib(src("bibliography"),size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
    if present("appendix"){
      next()
      v(1fr)
      heading-title([APPENDICES],listed:true)
      v(1fr)
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[APPENDIX #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix],outlined:false)
      if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
      chapters(src("appendix"))
    }
    if named and (present("biography") or present("publications")){
      next()
      heading-title([VITA],listed:true)
      if has(author){align(center,upper(author))}
      compact({
        src("biography")
        if present("publications"){
          v(line)
          [PUBLICATIONS AND PRESENTATIONS]
          parbreak()
          src("publications")
        }
      })
    }
  }
}
