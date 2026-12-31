#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let lead=15.6pt
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none,supplement:[Section])
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(above:12pt,below:9pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:12pt,below:9pt,sticky:true,align(center,upper(h.body)))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):h=>emph(h.body)
  show heading.where(level:4):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let identity()=if named{
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#a.name#if units.len()>0{[: #units.join("; ")]}])
      if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
    }
    let equal=au.filter(a=>a.at("equal_contribution",default:false))
    if equal.len()>1{footnote([#equal.map(a=>a.name).join(", ") should be considered joint first authors.])}
  }
  let contacts()=if named{
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let details=(a.at("department",default:""),a.at("address",default:""),a.at("location",default:""),if has(a.at("email",default:"")){[E-mail: #a.email]},if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}).filter(has)
      if units.len()+details.len()>0{block(width:100%,align(right,emph([#a.name #linebreak()#units.join(linebreak())#linebreak()#details.join(linebreak())])))}
    }
    sec("contact-details",[Contact details]);sec("author-note",[Author note])
  }
  let acknowledgments()=if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none)[Acknowledgements];s("acknowledgements");s("funding")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=("†","‡","§","¶").at(calc.rem(counter("export-table-note").get().first()-1,4))
          [#super(emph(mark))#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
      }
    }
  }
  let source(note)=if has(note){note;parbreak()}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words;p.captions;table-body(p.body);source(p.note);p.footnotes
    }
    else{p.body;p.captions;source(p.note);p.footnotes}
  })
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          if false{
            counter(figure.where(kind:table)).update(0)
            counter(figure.where(kind:image)).update(0)
            counter(math.equation).update(0)
          }
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else if n.pos().len()<=4{letter+"."+n.pos().slice(1).map(str).join(".")}else{none})
            show heading.where(level:1): h=>block(width:100%,above:lead+12pt,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show: if true{it=>it}else{it=>{
              show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
              show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
              set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
              it
            }}
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let capture(content,only:false)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately")
    show figure.where(kind:table):set figure(alt:"Table supplied separately")
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<export-art>])
      if not only{block(width:100%,align(center,[#f.supplement #n supplied separately.]))}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<export-art>])
      if not only{block([Table supplied separately.])}
    }
    if only{
      set math.equation(alt:"Equation")
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }else{content}
  }
  let replay()=context{
    let items=query(<export-art>).map(m=>m.value).filter(x=>(mode!="tables" or x.kind==table) and (mode!="figures" or x.kind==image))
    for (i,x) in items.enumerate(){
      if i>0{pagebreak(weak:true)}
      let cap=if x.title!=none{block(width:100%,below:6pt,sticky:true,[#strong[#if x.kind==table{[Table]}else{[Figure]} #x.n.] #x.title])}
      if x.kind==table{cap;table-body(x.body)}else{align(center,x.body);cap}
      source(x.note);x.translated;x.footnotes
    }
  }

  let appendix()=if has(s("appendix")){
    set heading(supplement:[Appendix],numbering:"A.1")
    counter(heading).update(0)
    show heading.where(level:1):h=>context block(width:100%,above:12pt,below:9pt,sticky:true,align(center,[APPENDIX #numbering("A",counter(heading).at(h.location()).first()) #upper(h.body)]))
    s("appendix")
  }
  let core()={show: oni-run-in-headings.with(levels:(3,));s("body");s("figures");s("tables")}
  let captions()=context{
    let rows=query(<export-art>).map(x=>x.value).filter(x=>x.title!=none)
    if rows.len()>0{heading(numbering:none)[Captions of Illustrations]}
    for x in rows{block([#x.supplement #x.n. #x.title]);if x.translated!=none{block(x.translated)}}
    sec("figure-legends",[Additional figure captions]);sec("table-legends",[Additional table captions])
  }
  let declarations()={
    let k=if named{"conflicts"}else{"conflicts-blind"}
    if has(s(k)) or (named and g("no_conflicts",d:false)){heading(numbering:none)[Conflict of Interest];if has(s(k)){s(k)}else{[The authors declare no conflict of interest.]}}
    sec(if named{"ai-use"}else{"ai-use-blind"},[AI use])
  }
  let supplemental()=if has(s("supplement")){heading(numbering:none)[Supporting Information];s("supplement")}
  if mode=="figures" or mode=="tables"{set footnote.entry(separator:none);capture(core(),only:true);replay();return}
  if mode=="appendix"{appendix();return}
  if mode=="supplement"{supplemental();return}
  title()
  if has(g("short_title")){block([Running title: #g("short_title")])}
  identity()
  if has(g("word_count")){block([Word count: #g("word_count")])}
  if mode=="title"{contacts();declarations();return}
  acknowledgments()
  sec("abstract",[Summary])
  if mode=="complete" and meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  if mode=="complete"{core()}else{capture(core())}
  sec("abbreviations",[Abbreviations])
  contacts()
  declarations()
  refs()
  if mode=="complete"{appendix();supplemental();sec("figure-legends",[Additional figure captions]);sec("table-legends",[Additional table captions])}
  else{
    captions()
    if has(s("appendix")){block([Appendices are supplied as a separate file.])}
    if has(s("supplement")){heading(numbering:none)[Supporting Information];[Additional Supporting Information can be found in the online version of this article at the publisher’s website.]}
  }
}
