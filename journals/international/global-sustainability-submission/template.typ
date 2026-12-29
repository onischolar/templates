#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"main")
  let kind=meta.at("article_type",default:"research")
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
  set page(paper:"a4",margin:25.4mm,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading:set block(above:13pt,below:7pt,sticky:true)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if meta.at("line_numbers",default:true) and mode in ("main","complete")
  show selector(figure).or(raw).or(footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  show figure:set block(above:12pt,below:12pt)
  set table(stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none},inset:(x:4pt,y:4pt),align:left+top)
  let title()={
    block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(aff.position(v=>v==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in aff.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for x in a.filter(x=>x.at("corresponding",default:false)){
        if x.at("email",default:"")!=""{block(width:100%,[Corresponding author: #x.name, #x.email])}
      }
    }
    if meta.at("word_count",default:"")!=""{[Word count: #meta.word_count];parbreak()}
  }
  let bib()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:4pt)}else{s("bib_manual")}
  }

  let note-counter=counter("gs-endnotes")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    note-counter.step()
    context{
      let n=note-counter.get().first()
      [#metadata((n:n,body:f.body))<gs-note>#super(str(n))]
    }
  }
  let endnotes()=context{
    let entries=query(<gs-note>).map(x=>x.value)
    if entries.len()>0 or has("notes"){
      heading(numbering:none)[Endnotes]
      for x in entries{block(width:100%,above:6pt,[#x.n. #x.body])}
      s("notes")
    }
  }
  let summary()={
    if kind!="intelligence" or has("non-technical-summary"){part("non-technical-summary","Non-Technical Summary",required:kind!="intelligence")}
    if kind!="intelligence" or has("abstract") or has("technical-summary"){
      heading(numbering:none)[Technical Summary]
      s("abstract");s("technical-summary");parbreak()
    }
    if meta.at("social_media_summary",default:"")!=""{
      heading(numbering:none)[Social Media summary]
      meta.social_media_summary;parbreak()
    }
    if meta.keywords_list.len()>0{[Keywords: #meta.keywords_list.join("; ")];parbreak()}
  }
  let statements()={
    if not meta.is_blind{
      part("acknowledgements","Acknowledgements",required:true)
      part("author-contributions","Author Contributions",required:true)
      part("funding","Financial Support",required:true)
    }
    part(if meta.is_blind{"competing-interests-blind"}else{"competing-interests"},"Conflicts of Interest",required:true)
    part("ethics-statement","Ethical Standards")
    part(if meta.is_blind{"data-availability-blind"}else{"data-availability"},"Data Availability Statement")
  }
  let supplementary()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure])
    show figure.where(kind:table):set figure(supplement:[Supplementary Table])
    set math.equation(numbering:"(S1)")
    heading(numbering:none)[Supplementary material]
    s("supplementary")
    if has("appendix"){heading(numbering:none)[Appendix];s("appendix")}
  }
  if mode=="supplement"{
    title();supplementary();endnotes();bib()
  }else{
    title();summary();s("body")
    part("tables","Tables");part("figures","Figures");part("figure-legends","Figure legends")
    statements()
    endnotes();bib()
    if mode=="complete"{
      if has("supplementary") or has("appendix"){pagebreak(weak:true);supplementary()}
    }else if has("supplementary") or has("appendix"){
      [Supplementary material is supplied separately.]
    }
  }
}
