#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:5pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let filled(x)=x not in (none,"",[],[ ])
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if filled(x){x}else{default}
  }
  let slot(k)=slots.at(k,default:[])
  let has(k)=filled(slot(k))
  let parts(c)=if c.has("children"){c.children}else{(c,)}
  let firstlevel(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let named=not meta.is_blind
  let author=names.join(", ")
  let doctor=get("degree_type",default:"masters")=="doctoral"
  let kind=if doctor{"dissertation"}else{"thesis"}
  let degree=get("degree",default:if doctor{"Doctor of Philosophy"}else{"Master of Arts"})
  let college=get("college")
  let department=get("department")
  let date=get("graduation_date")
  let year=if filled(date){date.split(" ").last()}else{""}
  let gap=15.6pt
  let line=27.6pt
  let single=1.8pt
  let bib-content=slot("bibliography")
  let bib=filled(bib-content) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","endnotes","appendix").any(has) or bib
  let full=main or ("abstract","dedication","acknowledgements","illustrations","abbreviations","symbols").any(has)
  let next()=pagebreak(weak:true)
  let title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
  let folio()=context align(right,counter(page).display("1"))
  let abstract-author=if named and filled(author){
    if filled(get("abstract_name")){upper(get("abstract_name"))}
    else{
      let words=author.split(" ")
      if words.len()>1{upper(words.last())+", "+upper(words.slice(0,-1).join(" "))}
      else{upper(author)}
    }
  }else{""}
  let institution=if filled(college){[the #college of Ohio University]}else{[Ohio University]}
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:("Times New Roman",) + latin-serif,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:it=>if type(it.dest)==str{
    text(fill:rgb("#0563c1"),it)
  }else{
    text(fill:black,it)
  }
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:99.6pt,bottom:1in),numbering:none,header:none,footer:none)
  {
    set par(first-line-indent:0pt)
    align(center,{
      if filled(meta.title){meta.title}
      if full or filled(get("degree")) or filled(college){
        v(1fr)
        [A #kind presented to\ the faculty of\ #institution]
        v(1fr)
        [In partial fulfillment\ of the requirements for the degree\ #degree]
        v(1fr)
      }else if filled(meta.title){v(line)}
      if filled(author){author;parbreak()}
      if filled(date){date;parbreak()}
      if named and filled(author) and filled(year) and get("copyright",default:"yes")=="yes"{
        [© #year #author. All Rights Reserved.]
      }
      if not full and not filled(college){[Ohio University]}
      if full{v(79pt)}
    })
  }
  if full{
    set page(numbering:"1",header:folio(),header-ascent:14pt,footer:none)
    counter(page).update(2)
    next()
    {
      set par(first-line-indent:0pt)
      align(center,{
        [This #kind titled]
        parbreak()
        if filled(meta.title){meta.title}
        v(1fr)
        if filled(author){[by];parbreak();upper(author)}
        v(1fr)
        [has been approved for]
        if filled(department){parbreak();[the #department]}
        if filled(college){parbreak();[and the #college by]}
        v(1fr)
        if named and filled(get("advisor")){
          get("advisor")
          if filled(get("advisor_title")) or filled(department){
            parbreak()
            get("advisor_title")
            if filled(department){[ of #department]}
          }
        }
        v(1fr)
        if named and filled(get("dean")){
          get("dean")
          if filled(college){parbreak();[Dean, #college]}
        }
        v(80pt)
      })
    }
    next()
    show heading:set text(weight:"bold",size:12pt)
    show heading:it=>block(width:100%,above:gap,below:gap,sticky:true,align(center,{
      set par(leading:gap,spacing:gap,first-line-indent:0pt)
      it
    }))
    if has("abstract"){
      title([Abstract])
      block(width:100%,{
        set par(leading:gap,spacing:gap,first-line-indent:0pt)
        let details=(abstract-author,degree,date,get("program")).filter(filled)
        if details.len()>0{details.join(", ");parbreak()}
        if filled(meta.title){meta.title;parbreak()}
        if named and filled(get("advisor")){[Director of #kind: #get("advisor")]}
      })
      {
        set par(first-line-indent:(amount:36pt,all:false))
        slot("abstract")
      }
      next()
    }
    if named and has("dedication"){
      title([Dedication])
      align(center+horizon,{
        set par(first-line-indent:0pt)
        emph(slot("dedication"))
      })
      next()
    }
    if named and has("acknowledgements"){title([Acknowledgments]);slot("acknowledgements");next()}
    let list(sel,head:false)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      if head{align(right,[Page])}
      show outline.entry:set block(above:5pt)
      show outline.entry:it=>if it.element.func()==heading and it.element.level==1 and it.element.numbering!=none{
        let lab=if it.element.supplement==[Appendix]{[Appendix]}else{[Chapter]}
        link(it.element.location(),it.indented([#lab #numbering(it.element.numbering,..counter(heading).at(it.element.location())):],[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
      }else{it}
      outline(title:none,target:sel,depth:5,indent:18pt)
    }
    if main{title([Table of Contents],listed:false);list(heading.where(outlined:true),head:true);next()}
    let auto-list(c,sel)=context if query(sel).len()>0{
      title(c)
      list(sel,head:true)
      next()
    }
    auto-list([List of Tables],figure.where(kind:table,outlined:true))
    auto-list([List of Figures],figure.where(kind:image,outlined:true))
    let front(k,c)=if has(k){title(c);slot(k);next()}
    front("illustrations",[List of Illustrations])
    front("abbreviations",[List of Abbreviations])
    front("symbols",[List of Symbols])
    if main{
      counter(heading).update(0)
      set heading(numbering:"1",supplement:[Chapter])
      show heading.where(level:2):set heading(numbering:none,supplement:[Section])
      show heading.where(level:3):set heading(numbering:none,supplement:[Section])
      show heading.where(level:4):set heading(numbering:none,supplement:[Section])
      show heading.where(level:5):set heading(numbering:none,supplement:[Section])
      show heading:it=>{
        if it.level==4{strong[#it.body. ]}
        else if it.level>=5{strong(emph[#it.body. ])}
        else{
          block(width:100%,above:gap,below:gap,sticky:true,align(if it.level==1{center}else{left},{
            set par(leading:gap,spacing:gap,first-line-indent:0pt)
            if it.numbering!=none{[Chapter #context numbering(it.numbering,..counter(heading).at(it.location())): ]}
            if it.level==3{emph(it.body)}else{it.body}
          }))
        }
      }
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure:set block(above:line,below:line)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:if get("figure_position",default:"top")=="bottom"{bottom}else{top})
      show: oni-figures.with(layout:p=>{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        let caption()=block(width:100%,above:0pt,below:0pt,sticky:p.above,align(left,{
          if filled(p.number){strong(p.number);parbreak()}
          emph(p.title)
          if filled(p.translated){parbreak();p.translated}
        }))
        if p.above{
          p.words
          caption()
          v(5pt)
          block(width:100%,above:0pt,below:0pt,align(left,p.body))
        }else{
          block(width:100%,above:0pt,below:0pt,align(left,p.body))
          v(5pt)
          caption()
        }
        if p.note!=none{block(width:100%,above:3pt,align(left,p.note))}
        p.footnotes
      })
      show quote.where(block:true):set block(inset:(left:36pt))
      show quote.where(block:true):set par(first-line-indent:(amount:36pt,all:false))
      show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
      let chapters(c)=for x in parts(oni-run-in-headings(c)){
        if firstlevel(x){next()}
        x
      }
      if has("introduction"){
        if not parts(slot("introduction")).any(firstlevel){heading(level:1)[Introduction]}
        chapters(slot("introduction"))
      }
      if has("body"){chapters(slot("body"))}
      if has("conclusion"){
        next()
        if not parts(slot("conclusion")).any(firstlevel){heading(level:1)[Conclusion]}
        chapters(slot("conclusion"))
      }
      if has("endnotes"){next();title([Notes]);slot("endnotes")}
      if bib{
        next();title([References])
        render-bib(bib-content,size:12pt,leading:gap,entry-spacing:gap,hanging-indent:36pt)
      }
      if has("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:"A",supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:2):set heading(numbering:none,outlined:false)
        show heading.where(level:3):set heading(numbering:none,outlined:false)
        show heading.where(level:4):set heading(numbering:none,outlined:false)
        show heading.where(level:5):set heading(numbering:none,outlined:false)
        show heading.where(level:1):it=>block(width:100%,above:gap,below:gap,sticky:true,align(center,[
          Appendix #context numbering(it.numbering,..counter(heading).at(it.location())): #it.body
        ]))
        if not parts(slot("appendix")).any(firstlevel){heading(level:1)[Supplementary Material]}
        chapters(slot("appendix"))
      }
    }
  }
}
