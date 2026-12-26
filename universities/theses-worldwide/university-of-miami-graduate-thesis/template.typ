#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left,continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:5pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let filled(x)=x not in (none,"",[],[ ])
  let get(key,default:"")={
    let v=meta.at(key,default:default)
    if filled(v){v}else{default}
  }
  let slot(key)=slots.at(key,default:[])
  let has(key)=filled(slot(key))
  let parts(c)=if c.has("children"){c.children}else{(c,)}
  let is-chapter(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let category=get("degree_type",default:"phd")
  let doctoral=category in ("phd","edd")
  let typeword=if doctoral{"dissertation"}else{"thesis"}
  let degree=get("degree",default:("ma":"Master of Arts","ms":"Master of Science","phd":"Doctor of Philosophy","edd":"Doctor of Education").at(category))
  let abbr=("ma":"M.A.","ms":"M.S.","phd":"Ph.D.","edd":"Ed.D.").at(category)
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=names.join(", ")
  let named=not meta.is_blind
  let award=get("graduation_date")
  let bib-content=slot("bibliography")
  let bib=filled(bib-content) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","endnotes","appendix").any(has) or bib
  let full=main or ("abstract","dedication","acknowledgements","preface","illustrations","abbreviations","symbols","vita").any(has)
  let body-line=27.6pt
  let gap=15.6pt
  let single=1.8pt
  let next()=pagebreak(weak:true)
  let folio(f)=context align(center,counter(page).display(f))
  let title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
  let reversed=if named and filled(author){
    if filled(get("abstract_name")){upper(get("abstract_name"))}
    else{
      let words=author.split(" ")
      if words.len()>1{upper(words.last())+", "+upper(words.slice(0,-1).join(" "))}
      else{upper(author)}
    }
  }else{""}
  let font=get("body_font",default:"serif")
  let stack=if font=="sans"{("Arial",)+latin-sans}else if font=="mono"{("Courier New",)+mono-stack}else{("Times New Roman",)+latin-serif}
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:stack,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:it=>if type(it.dest)==str{it.body}else{it}
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,header:none,footer:none)
  {
    set par(leading:single,spacing:single,first-line-indent:0pt)
    align(center,{
      if full{v(62pt)}
      [UNIVERSITY OF MIAMI]
      if filled(meta.title){v(if full{30pt}else{body-line});upper(meta.title)}
      if full or filled(get("degree")){
        v(42pt)
        if filled(author){[By];v(13.8pt);author;v(25pt)}
        [A #upper(typeword)]
        v(28pt)
        [Submitted to the Faculty\ of the University of Miami\ in partial fulfillment of the requirements for\ the degree of #degree]
        v(1fr)
        [Coral Gables, Florida]
        if filled(award){v(14pt);award}
        v(113pt)
      }else if filled(author){v(body-line);author}
    })
  }
  if full{
    next()
    align(bottom+center,{
      set par(leading:single,spacing:single,first-line-indent:0pt)
      if named and filled(author){
        if filled(award){[©#award.split(" ").last()];parbreak()}
        author;parbreak();[All Rights Reserved]
      }
      v(36pt)
    })
    next()
    {
      set par(leading:single,spacing:single,first-line-indent:0pt)
      align(center,{
        [UNIVERSITY OF MIAMI]
        v(28pt)
        [A #typeword submitted in partial fulfillment of\ the requirements for the degree of\ #degree]
        v(42pt)
        if filled(meta.title){upper(meta.title)}
        v(28pt)
        if filled(author){author}
      })
      v(40pt)
      [Approved:]
      let sig(n,t)=block(width:100%,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        line(length:48%,stroke:.6pt)
        if named and filled(get(n)){parbreak();get(n)}
        if named and filled(get(t)){parbreak();get(t)}
      })
      let person(n,t)=sig(n,t)
      v(38pt)
      grid(columns:(259pt,1fr),column-gutter:0pt,row-gutter:if category=="phd"{50pt}else{52pt},align:left+top,
        person("advisor","advisor_title"),person("committee_one","committee_one_title"),
        if category=="phd" or category=="edd"{person("committee_two","committee_two_title")}else{person("external_member","external_title")},
        person("dean","dean_title"),
        ..if category=="phd"{(person("external_member","external_title"),[])}else{()},
      )
    }
    next()
    if has("abstract"){
      {
        set par(leading:single,spacing:single,first-line-indent:0pt)
        v(46pt)
        grid(columns:(2fr,1fr),column-gutter:12pt,align:(left+top,right+top),
          {
            if filled(reversed){reversed;parbreak()}
            if filled(meta.title){underline(meta.title)}
          },
          {
            [(#abbr#if filled(get("program")){[, #get("program")]})]
            if filled(award){parbreak();[(#award)]}
          },
        )
        v(14pt)
        [Abstract of a #typeword at the University of Miami.]
        v(14pt)
        let supervisor=get("abstract_supervisor",default:get("advisor"))
        if named and filled(supervisor){[#upper(typeword.at(0))#typeword.slice(1) supervised by #supervisor.];parbreak()}
        if main{[No. of pages in text. (#context counter(page).at(label("miami-etd-end")).first())]}
        v(38pt)
      }
      {
        set par(first-line-indent:(amount:18pt,all:true))
        slot("abstract")
      }
    }
    next()
    set page(numbering:"i",footer:folio("i"),footer-descent:20pt)
    counter(page).update(3)
    show heading:set text(weight:"bold",size:12pt)
    show heading:it=>block(width:100%,above:gap,below:gap,sticky:true,align(center,{
      set par(first-line-indent:0pt)
      it
    }))
    if named and has("dedication"){title([DEDICATION],listed:false);slot("dedication");next()}
    if named and has("acknowledgements"){title([ACKNOWLEDGMENTS],listed:false);slot("acknowledgements");next()}
    if has("preface"){title([PREFACE],listed:false);slot("preface");next()}
    let list(sel,heads:false)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:5pt)
      show outline.entry:it=>if it.element.func()==heading and it.element.level==1 and it.element.numbering!=none{
        let label-text=if it.element.supplement==[Appendix]{[Appendix]}else{[Chapter]}
        link(it.element.location(),it.indented([#label-text #numbering(it.element.numbering,..counter(heading).at(it.element.location()))],[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
      }else{it}
      outline(title:none,target:sel,depth:5,indent:18pt)
    }
    if main{title([TABLE OF CONTENTS],listed:false);list(heading.where(outlined:true));next()}
    let figures(c,sel)=context if query(sel).len()>0{title(c);list(sel);next()}
    figures([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    figures([LIST OF TABLES],figure.where(kind:table,outlined:true))
    let front(key,heading-text)=if has(key){title(heading-text);slot(key);next()}
    front("illustrations",[LIST OF ILLUSTRATIONS])
    front("abbreviations",[LIST OF ABBREVIATIONS])
    front("symbols",[LIST OF SYMBOLS])
    if main{
      set page(numbering:"1",footer:folio("1"),footer-descent:20pt)
      counter(page).update(1)
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter])
      show heading.where(level:2):set heading(supplement:[Section])
      show heading.where(level:3):set heading(supplement:[Section])
      show heading.where(level:4):set heading(supplement:[Section])
      show heading.where(level:5):set heading(supplement:[Section])
      show heading:it=>block(width:100%,above:if it.level==1{gap}else{gap+12pt},below:gap,sticky:true,align(if it.level==1{center}else{left},{
        set par(first-line-indent:0pt)
        if it.numbering!=none{
          if it.level==1{[Chapter #context numbering(it.numbering,..counter(heading).at(it.location())): ]}
          else{context numbering(it.numbering,..counter(heading).at(it.location()));[ ]}
        }
        it.body
      }))
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.caption:set text(size:12pt)
      show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:table):set figure(gap:5pt)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:body-line,below:body-line)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:30pt,right:30pt))
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      let chapters(c)=for x in parts(c){if is-chapter(x){next()};x}
      if has("introduction"){
        if not parts(slot("introduction")).any(is-chapter){heading(level:1)[Introduction]}
        chapters(slot("introduction"))
      }
      if has("body"){chapters(slot("body"))}
      if has("conclusion"){
        next()
        if not parts(slot("conclusion")).any(is-chapter){heading(level:1)[Conclusion]}
        chapters(slot("conclusion"))
      }
      if has("endnotes"){next();title([NOTES]);slot("endnotes")}
      if bib{next();title([REFERENCES]);render-bib(bib-content,size:12pt,leading:single,entry-spacing:13.8pt,hanging-indent:36pt)}
      if has("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:gap,below:gap,sticky:true,align(center,[Appendix #context numbering(it.numbering,..counter(heading).at(it.location())): #it.body]))
        if not parts(slot("appendix")).any(is-chapter){heading(level:1)[Supplementary Material]}
        chapters(slot("appendix"))
      }
      [#metadata(none)<miami-etd-end>]
    }
    if named and has("vita"){
      next()
      set page(numbering:none,footer:none)
      title([VITA],listed:false)
      slot("vita")
    }
  }
}
