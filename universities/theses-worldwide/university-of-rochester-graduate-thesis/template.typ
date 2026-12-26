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
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let named=not meta.is_blind
  let author=names.join(", ")
  let doctoral=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree",default:if doctoral{"Doctor of Philosophy"}else{"Master of Science"})
  let sans=get("body_font",default:"serif")=="sans"
  let sz=if sans{11pt}else{12pt}
  let factor=1.15
  let gap=sz*(2*factor - 1)
  let line-height=sz*2*factor
  let single=sz*.15
  let bib-content=slot("bibliography")
  let bib=filled(bib-content) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","endnotes","appendix").any(has) or bib
  let full=main or ("dedication","vita","acknowledgements","abstract","contributors","funding","disclaimer","illustrations","abbreviations","symbols").any(has)
  let next()=pagebreak(weak:true)
  let folio(f)=context align(right,counter(page).display(f))
  let title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
  let advisor=get("advisor")
  let coadvisor=get("coadvisor")
  let chapter-numbering=get("figure_numbering",default:"continuous")=="chapter"
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:if sans{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif},size:sz,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:18pt,all:true),justify:false)
  set page(paper:"us-letter",margin:1.25in,numbering:none,header:none,footer:none)
  {
    set par(first-line-indent:0pt)
    align(center,{
      if filled(meta.title){meta.title}
      if full or filled(get("department")) or filled(get("school")){
        v(1fr)
        if filled(author){[by];v(24pt);author;v(24pt)}
        [Submitted in Partial Fulfillment of the\ Requirements for the Degree\ #degree]
        v(24pt)
        if named and filled(advisor){
          [Supervised by Professor #advisor#if filled(coadvisor){[ and Professor #coadvisor]}]
          parbreak()
        }
        if filled(get("department")){get("department");parbreak()}
        if filled(get("school")){get("school")}
        v(1fr)
        {
          set par(leading:single+6pt,spacing:single+6pt)
          [University of Rochester\ Rochester, New York]
        }
        if filled(get("graduation_year")){v(43pt);get("graduation_year")}
        v(44pt)
      }else{
        if filled(author){v(line-height);author}
        v(line-height)
        [University of Rochester]
      }
    })
  }
  if full{
    set page(numbering:"i",header:folio("i"),header-ascent:24pt,footer:none)
    counter(page).update(2)
    next()
    show heading:set text(weight:"bold",size:sz)
    show heading:it=>block(width:100%,above:gap,below:gap+8pt,sticky:true,align(center,{
      set par(first-line-indent:0pt)
      it
    }))
    if named and has("dedication"){title([Dedication],listed:false);slot("dedication");next()}
    let list(sel,fig-list:false,kind-name:[Table])={
      set par(leading:gap,spacing:gap,first-line-indent:0pt)
      if fig-list{
        grid(columns:(64pt,1fr,36pt),column-gutter:6pt,align:(left+top,left+top,right+top),kind-name,[Title],[Page])
        v(6pt)
      }
      show outline.entry:set block(above:gap)
      show outline.entry:it=>{
        if fig-list{
          link(it.element.location(),grid(columns:(64pt,1fr,36pt),column-gutter:6pt,align:(left+top,left+top,right+top),
            it.prefix(),it.body(),it.page()))
        }else if it.element.func()==heading and it.element.level==1 and it.element.numbering!=none{
          let unit=if it.element.supplement==[Appendix]{[Appendix]}else{[Chapter]}
          link(it.element.location(),it.indented([#unit #numbering(it.element.numbering,..counter(heading).at(it.element.location())):],[#it.body() #box(width:1fr,repeat([.],gap:.12em)) #it.page()]))
        }else{it}
      }
      outline(title:none,target:sel,depth:5,indent:18pt)
    }
    if main or ("vita","acknowledgements","abstract","contributors","funding","disclaimer").any(has){
      title([Table of Contents],listed:false)
      list(heading.where(outlined:true))
      next()
    }
    if named and has("vita"){title([Biographical Sketch]);slot("vita");next()}
    if named and has("acknowledgements"){title([Acknowledgments]);slot("acknowledgements");next()}
    if has("abstract"){title([Abstract]);slot("abstract");next()}
    if named and (has("contributors") or has("funding")){
      title([Contributors and Funding Sources])
      if has("contributors"){slot("contributors")}
      if has("funding"){parbreak();slot("funding")}
      next()
    }
    if has("disclaimer"){title([Disclaimer]);slot("disclaimer");next()}
    let figures(c,sel,kind-name)=context if query(sel).len()>0{
      title(c);list(sel,fig-list:true,kind-name:kind-name);next()
    }
    figures([List of Tables],figure.where(kind:table,outlined:true),[Table])
    figures([List of Figures],figure.where(kind:image,outlined:true),[Figure])
    let front(key,c)=if has(key){title(c);slot(key);next()}
    front("illustrations",[List of Schemes])
    front("abbreviations",[List of Abbreviations])
    front("symbols",[List of Symbols])
    if main{
      set page(numbering:"1",header:folio("1"),header-ascent:24pt,footer:none)
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading:it=>block(width:100%,above:gap+8pt,below:gap+8pt,sticky:true,align(if it.level==1{center}else{left},{
        set par(first-line-indent:0pt)
        if it.numbering!=none{
          if it.level==1{[Chapter #context numbering(it.numbering,..counter(heading).at(it.location())): ]}
          else{context numbering(it.numbering,..counter(heading).at(it.location()));[ ]}
        }
        it.body
      }))
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:table):set figure(gap:5pt)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:gap,below:gap)
      show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt,right:36pt))
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(numbering:if chapter-numbering{n=>[#counter(heading).get().first().#n]}else{"1"})
      let chapters(c)=for x in parts(c){
        if major(x){
          next()
          if chapter-numbering{
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
          }
        }
        x
      }
      if has("introduction"){
        if not parts(slot("introduction")).any(major){heading(level:1)[Introduction]}
        chapters(slot("introduction"))
      }
      if has("body"){chapters(slot("body"))}
      if has("conclusion"){
        next()
        if not parts(slot("conclusion")).any(major){heading(level:1)[Conclusion]}
        chapters(slot("conclusion"))
      }
      if has("endnotes"){next();title([Notes]);slot("endnotes")}
      if bib{
        next();title([References])
        render-bib(bib-content,size:sz,leading:single,entry-spacing:single+sz*.5,hanging-indent:36pt)
      }
      if has("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Section])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:gap+8pt,below:gap+8pt,sticky:true,align(center,[Appendix #context numbering(it.numbering,..counter(heading).at(it.location())): #it.body]))
        set figure(numbering:if chapter-numbering{n=>[#numbering("A",counter(heading).get().first()).#n]}else{"1"})
        if not parts(slot("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(slot("appendix"))
      }
    }
  }
}
