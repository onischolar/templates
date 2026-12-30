#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"main")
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
  set page(paper:"a4",margin:20mm,numbering:"1")
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:3pt,spacing:4pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading:set block(above:13pt,below:7pt,sticky:true)
  show selector(figure).or(raw).or(footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(justify:false)
  show figure:set block(above:12pt,below:12pt)
  set table(stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none},inset:(x:4pt,y:4pt),align:left+top)
  let title()={
    block(width:100%,below:10pt,text(weight:"bold",size:17.5pt,meta.title))
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(aff.position(v=>v==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in aff.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    }
    for x in a{
      if x.at("email",default:"")!=""{block(width:100%,[#x.name#if x.at("corresponding",default:false){[ (corresponding author)]}: #x.email])}
      if x.at("orcid",default:"")!=""{block(width:100%,[ORCID (#x.name): #x.orcid])}
      if x.at("present_address",default:"")!=""{block(width:100%,[Present address (#x.name): #x.present_address])}
      if x.at("note",default:"")!=""{block(width:100%,[Author note (#x.name): #x.note])}
    }
    if not meta.is_blind{part("author-note","Author note");part("present-address","Present address")}
    if meta.at("running_title",default:"")!=""{[Running title: #meta.running_title];parbreak()}
    for (k,label) in (("word_count","Word count"),("figure_count","Figures"),("table_count","Tables")){
      if meta.at(k,default:"")!=""{[#label: #meta.at(k)];parbreak()}
    }
    if has("supplementary"){[Supplementary material included.];parbreak()}
  }
  let bib()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:2pt)}else{s("bib_manual")}
  }
  let table-with-notes(body,id,note:none)={
    counter("zkri-table-note").update(0)
    context {
      {
        show footnote:f=>{
          counter("zkri-table-note").step()
          context{
            let mark=numbering("a",counter("zkri-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<zkri-table-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      for item in query(<zkri-table-note>).filter(m=>m.value.id==id){block(width:100%,above:4pt,text(size:9pt,[#super(item.value.mark) #item.value.body]))}
    }
  }
  let capture(content,source-only:false,images-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)): f=>context{
      if images-only and f.kind==table{f;return}
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,loc:f.location()))<prism-art>])
      if not source-only{block(width:100%,if f.kind==table{[Place Table #n near here.]}else{[Figure #n artwork is supplied separately.]})}
    }
    show table:t=>if images-only{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:[],loc:none))<prism-art>#if not source-only{block(width:100%,[Place unnumbered table near here.])}])}
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,translated:none,note:none,footnotes:[]))<prism-art>#if not source-only{block(width:100%,[Figure artwork is supplied separately.])}])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<hidden-note>).any(m=>m.value==e.note.location()) and not query(<zkri-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let deferred(k,legends:false)=context{
    let items=query(<prism-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{heading(numbering:none)[Figure captions]}
    for (i,x) in items.enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      let cap=if x.title!=none or x.n!=none{block(width:100%,sticky:k==table,below:5pt,[#strong[#x.supplement #x.n.] #x.title])}
      if k==table{cap;if x.loc!=none{table-with-notes(x.body,x.loc,note:x.note)}else{x.body}}else{if not legends{align(center,x.body)};cap}
      if x.translated!=none{x.translated}
      if k!=table or x.loc==none{if x.note!=none{x.note};x.footnotes}
    }
  }

  let front()={
    part("abstract","Abstract")
    if meta.keywords_list.len()>0{[Keywords: #meta.keywords_list.map(lower).sorted().join("; ")];parbreak()}
  }
  let safe(k)=if meta.is_blind{k+"-blind"}else{k}
  let declarations(main:false)={
    if not main{heading(numbering:none)[Ethical and Legal Declarations]}
    part(safe("research-ethics"),"Research ethics",required:not main)
    part(safe("informed-consent"),"Informed consent",required:not main)
    if not meta.is_blind{part("author-contributions","Author contributions",required:true)}
    part("ai-disclosure","Use of large language models, AI and machine learning tools",required:true)
    part(safe("competing-interests"),"Conflict of interest",required:true)
    if not meta.is_blind{part("funding","Research funding",required:true)}
    part(safe("data-availability"),"Data availability statement",required:true)
  }
  let appendix()={
    if has("appendix"){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context block(width:100%,sticky:true,above:13pt,below:7pt,strong([Appendix #numbering("A",counter(heading).get().first()). #h.body]))
      s("appendix")
    }
  }
  let graphical()={
    if has("graphical-abstract"){
      show figure:f=>f.body
      align(center,block(width:54mm,s("graphical-abstract")))
    }
    if has("graphical-abstract-summary"){s("graphical-abstract-summary")}
  }
  let manuscript()={
    front();s("body");appendix()
    if not meta.is_blind and meta.at("deposit_id",default:"")!=""{[Data deposit: #meta.deposit_id];parbreak()}
    if not meta.is_blind{part("acknowledgements","Acknowledgments")}
    s("tables");s("figures")
  }
  let letter()={
    if not meta.is_blind{
      part("cover-letter","Cover letter")
      part("response-letter","Response to reviewers")
      part("reviewer-suggestions","Suggested reviewers")
      part("reviewer-exclusions","Excluded reviewers and justification")
    }
  }
  if mode=="cover-letter"{title();letter()}
  else if mode=="declarations"{title();declarations()}
  else if mode=="graphical-abstract"{graphical()}
  else if mode=="supplement"{title();part("supplementary","Supplementary material");bib()}
  else if mode in ("figures","tables"){
    capture(manuscript(),source-only:true)
    deferred(if mode=="tables"{table}else{image})
    if mode=="figures"{part("figure-legends","Figure legends")}
  }else{
    title()
    if mode!="complete"{
      capture(manuscript())
      declarations(main:true);bib();deferred(table);deferred(image,legends:true)
      part("figure-legends","Figure legends")
    }else{
      show figure.where(kind:table):f=>context{
        let p=oni-parts(f)
        if p==none{return f}
        let body=table-with-notes(p.body,f.location(),note:p.note)
        oni-figure-layout((..p,body:body,note:none,footnotes:none))
      }
      manuscript();declarations(main:true);part("figure-legends","Figure legends");bib()
    }
    if mode=="complete"{
      if has("graphical-abstract") or has("graphical-abstract-summary"){pagebreak(weak:true);heading(numbering:none)[Graphical abstract];graphical()}
      letter()
      part("supplementary","Supplementary material")
    }else{
      if has("supplementary"){[Supplementary material is supplied separately.];parbreak()}
      if not meta.is_blind and ("cover-letter","response-letter","reviewer-suggestions","reviewer-exclusions").any(has){[The cover letter and reviewer information are supplied separately.];parbreak()}
      if has("graphical-abstract") or has("graphical-abstract-summary"){parbreak();[Graphical abstract is supplied separately.]}
    }
  }
}
