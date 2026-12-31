#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"initial")
  let a=if meta.is_blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[],[ ],"")
  let part(k,h,required:false)=if has(k) or required{
    heading(numbering:none,outlined:false,h)
    if has(k){s(k);parbreak()}
  }
  let name(u)=if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}
  let units(x)=x.at("affiliation_list",default:()).map(name).filter(v=>v!="").dedup()
  let aff=a.map(units).flatten().dedup()
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading:set block(above:13pt,below:7pt,sticky:true)
  show selector(figure).or(raw).or(footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  show figure:set block(above:12pt,below:12pt)
  let marks-note(k)=("†","‡","§","¶").at(calc.rem(k - 1,4))*(calc.floor((k - 1)/4)+1)
  let table-note-number(n)={
    let notes=query(footnote.entry).map(it=>it.note)
    let own=notes.position(it=>it.numbering==table-note-number and counter(footnote).at(it.location()).first()==n)
    let k=if own==none{n}else{notes.slice(0,own+1).filter(it=>it.numbering==table-note-number).len()}
    marks-note(k)
  }
  let body-note-number(n)={
    let notes=query(footnote.entry).map(it=>it.note)
    let own=notes.position(it=>it.numbering==body-note-number and counter(footnote).at(it.location()).first()==n)
    let k=if own==none{n}else{notes.slice(0,own+1).filter(it=>it.numbering==body-note-number).len()}
    str(k)
  }
  set footnote(numbering:body-note-number)
  show table: set footnote(numbering:table-note-number)
  set table(stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none},inset:(x:4pt,y:4pt),align:left+top)
  let title()={
    block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(aff.position(v=>v==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}#if x.at("note",default:"")!="" or x.at("present_address",default:"")!=""{footnote([#x.at("note",default:"") #x.at("present_address",default:"")])}]).join(", "))
      for (i,u) in aff.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for x in a{
        if x.at("email",default:"")!=""{block(width:100%,[#x.name: #x.email])}
        if x.at("orcid",default:"")!=""{block(width:100%,[ORCID: #x.orcid])}
      }
    }
    if meta.at("running_title",default:"")!=""{[Running title: #meta.running_title];parbreak()}
  }
  let bib()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:4pt)}else{s("bib_manual")}
  }
  let capture(content,source-only:false)={
    show figure: f=>context{
      if f.kind==table and not source-only {f;return}
      if f.kind not in (image,table){if not source-only{f};return}
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<prism-art>])
      if not source-only{block(width:100%,[Figure #n is supplied separately.])}
    }
    show table:t=>if source-only{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:[]))<prism-art>])
    }else{t}
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,translated:none,note:none,footnotes:[]))<prism-art>#if not source-only{block(width:100%,[Figure artwork is supplied separately.])}])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<hidden-note>).any(m=>m.value==e.note.location()){e}}
  let deferred(k,legends:false)=context{
    let items=query(<prism-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{heading(numbering:none,if k==table{[Table captions]}else{[Figure captions]})}
    for x in items{
      if not legends{pagebreak(weak:true)}
      let cap=if x.title!=none or x.n!=none{block(width:100%,sticky:k==table,below:5pt,[#strong[#x.supplement #x.n.] #x.title])}
      if k==table{
        cap
        if not legends{
          x.body
        }
      }else{if not legends{align(center,x.body)};cap}
      if x.translated!=none{x.translated}
      if x.note!=none{x.note}
      x.footnotes
    }
  }


  let safe(k)=if meta.is_blind{k+"-blind"}else{k}
  let declarations()={
    if not meta.is_blind{part("author-contributions","Author contributions",required:true)}
    part(safe("data-availability"),"Data availability statement",required:true)
    if not meta.is_blind and (has("acknowledgements") or has("funding")){
      heading(numbering:none)[Acknowledgments]
      s("acknowledgements")
      if has("funding"){parbreak();s("funding")}
      parbreak()
    }
    part(safe("competing-interests"),"Conflict of interest",required:true)
    part(safe("ethics-statement"),"Ethics approval")
    part(safe("consent"),"Patient consent")
    part("permission","Permission to reproduce material")
    part("trial-registration","Clinical trial registration")
    part("ai-disclosure","Declaration of AI use")
  }
  let front()={
    let fields=(("abstract-introduction","Introduction"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusions"))
    if has("abstract") or fields.any(x=>has(x.first())){
      heading(numbering:none)[Abstract]
      if has("abstract"){s("abstract");parbreak()}
      for (key,label) in fields{if has(key){block(width:100%,[*#label:* #s(key)])}}
    }
    if meta.keywords_list.len()>0{[Keywords: #meta.keywords_list.join("; ")];parbreak()}
    part("practitioner-points","Practitioner Points")
    s("body")
    s("figures");s("tables")
  }
  let appendix()=if has("appendix"){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let from=if i==0{0}else{starts.at(i)}
      let to=starts.at(i+1,default:pieces.len())
      counter(heading).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:7pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(from,to).join()
      }
    }
  }
  let ga-image()={
    show figure:f=>f.body
    set image(width:50mm,height:60mm,fit:"contain")
    align(center+horizon,s("graphical-abstract"))
  }
  if mode=="title-page"{title()}
  else if mode=="graphical-text"{s("graphical-toc-summary")}
  else if mode=="graphical-image"{
    set page(width:50mm,height:60mm,margin:0pt,numbering:none)
    ga-image()
  }
  else if mode=="appendix"{title();appendix();bib()}
  else if mode=="supplement"{title();part("supplementary","Supporting information");bib()}
  else if mode in ("figures","tables"){
    capture(front(),source-only:true)
    deferred(if mode=="tables"{table}else{image})
    if mode=="figures"{part("figure-legends","Figure legends")}
  }else{
    title()
    if mode=="separate-art"{capture(front())}else{front()}
    declarations();bib()
    if mode=="separate-art"{deferred(image,legends:true)}
    part("figure-legends","Additional figure legends")
    if mode=="complete"{
      if has("appendix"){pagebreak(weak:true);appendix()}
      if has("supplementary"){pagebreak(weak:true);part("supplementary","Supporting information")}
      if has("graphical-toc-summary") or has("graphical-abstract"){
        pagebreak(weak:true)
        part("graphical-toc-summary","Graphical abstract text")
        if has("graphical-abstract"){heading(numbering:none)[Graphical abstract];ga-image()}
      }
    }else{
      if has("appendix"){[Appendices are supplied separately.];parbreak()}
      if has("supplementary"){[Supporting information is supplied separately.];parbreak()}
      if has("graphical-toc-summary") or has("graphical-abstract"){[Graphical abstract text and image are supplied separately.];parbreak()}
    }
  }
}
