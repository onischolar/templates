#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"submission")
  let main=mode in ("submission","complete")
  let kind=g("article_type",d:"research")
  let inline=false
  let lead=15.6pt
  let single=1.8pt
  
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading.where(level:1): h=>block(width:100%,above:43.2pt,below:lead,sticky:true,{set text(size:14pt,weight:"bold");set par(first-line-indent:0pt,leading:lead,spacing:0pt);upper(h.body)})
  show heading.where(level:2): h=>block(width:100%,above:lead,below:lead,sticky:true,{set text(size:12pt,weight:"bold",style:"italic");set par(first-line-indent:0pt,leading:lead,spacing:0pt);h.body})
  show heading.where(level:3): h=>strong[#h.body. ]
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)")
  show figure: set block(above:6pt,below:6pt)
  show raw.where(block:true):set block(above:6pt,below:6pt)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:0pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  set table(align:left+top,inset:4pt)
  set table.header(repeat:false)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:0pt)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:0pt)
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let prefix=if kind=="brief"{[Brief Report: ]}else if kind=="systematic"{[Systematic Review: ]}else if kind=="scoping"{[Scoping Review: ]}else{[]}
  let title()=if has(meta.title){block(width:100%,below:27.6pt,sticky:true,{set text(size:14pt,weight:"bold");set par(first-line-indent:0pt,leading:single,justify:false);if has(prefix) and not lower(number-text(meta.title)).starts-with(lower(number-text(prefix))){prefix};meta.title})}
  let identity()=if named{
    let correspondent=au.find(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if correspondent==none{correspondent=au.find(a=>has(a.at("email",default:"")))}
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#a.name#if a==correspondent{text("*")}#if units.len()>0{[: #units.join("; ")]}#if has(a.at("email",default:"")){[; #a.email]}#if has(a.at("address",default:"")){[; #a.address]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}#if has(a.at("present_address",default:"")){[; present address: #a.present_address]}#if a==correspondent{[ (Correspondence)]}])
      if named{for (label,k) in (("Department","department"),("Location","location"),("Telephone","phone"),("Author note","note")){let v=a.at(k,default:"");if has(v){block([#label: #v])}}}
    }
    s("author-details");s("author-note")
    

    
  }
  let abstract()={
    if has(s("abstract")){block(width:100%,below:13.8pt,[#text(size:14pt,weight:"bold")[ABSTRACT]]);block(width:100%,below:27.6pt,{set par(first-line-indent:0pt,leading:single,spacing:0pt);s("abstract")})}
    if meta.keywords_list.len()>0{block(width:100%,{set par(first-line-indent:0pt,leading:single,spacing:0pt);[#strong(emph[Keywords:]) #meta.keywords_list.join(", ")]})}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:single,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body,note:none)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(emph(mark))#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context{
      let ns=query(selector(<export-table-note>).after(start).before(here()))
      if has(note) or ns.len()>0{block(width:100%,above:4pt,{set text(size:10pt);set par(first-line-indent:0pt,leading:1.5pt,spacing:0pt);emph[Note. ];if has(note){note};for (i,m) in ns.enumerate(){if i>0 or has(note){[; ]};[#super(emph(m.value.mark)) #m.value.body]}})}
    }
  }

  let source(note)=if has(note){note;parbreak()}
  let caption(p)=if p.number!=none{block(width:100%,sticky:true,[#strong(p.number). #p.title]);p.translated}else{p.captions}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      
      p.words;caption(p);table-body(p.body,note:p.note);p.footnotes
    }
    else{caption(p);p.body;source(p.note);p.footnotes}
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
          
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else if n.pos().len()<=3{letter+"."+n.pos().slice(1).map(str).join(".")}else{none})
            show heading.where(level:1): h=>block(width:100%,above:lead+12pt,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))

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
      if not only{block(width:100%,align(center,[\[Insert #f.supplement #n about here\]]))}
    }
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Fig.],body:i,title:none,note:none,translated:none,footnotes:none))<export-art>#if not only{block([Uncaptioned illustration supplied separately.])}])
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<export-art>])
      if not only{pdf.artifact(block([\[Insert table about here\]]))}
    }
    if only{
      set math.equation(alt:"Equation")
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(target)=context{
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==target)
    for (i,x) in items.enumerate(){
      if i>0 or main{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:single,spacing:0pt)
      if x.title!=none{block(width:100%,below:6pt,sticky:true,[#strong[#if x.kind==table{[Table]}else{[Figure]} #x.n.] #x.title])}
      if x.kind==table{table-body(x.body,note:x.note)}else{align(center,x.body);source(x.note)}
      x.translated;x.footnotes
    }
  }
  let figure-legends()=context{
    let figs=query(<export-art>).map(m=>m.value).filter(x=>x.kind==image)
    if figs.len()>0{heading(numbering:none)[Figure captions];for x in figs{
      if x.n!=none{block([*Figure #x.n:* #x.title])}else if x.title!=none{block(x.title)}
      source(x.note);x.translated;x.footnotes
    }}
    sec("figure-legends",[Additional figure captions])
  }
  let subsec(k,h)=if has(s(k)){heading(level:2,numbering:none,outlined:false,h);s(k);parbreak()}
  let contents()={
    let fixed=("introduction","background","data-methods","results","discussion-conclusion")
    let body=s("body")
    if fixed.any(k=>has(s(k))){
      if kind=="research"{sec("introduction",[Introduction])}
      else if has(s("introduction")) or has(s("background")){heading(numbering:none)[Introduction and Background];s("introduction");s("background")}
      if has(body){
        // If a draft uses the generic body alongside fixed sections, retain it as subordinate material.
        show heading.where(level:1): h=>block(width:100%,above:lead,below:lead,sticky:true,{set text(size:12pt,weight:"bold",style:"italic");set par(first-line-indent:0pt,leading:lead,spacing:0pt);h.body})
        oni-run-in-headings(body,levels:(3,))
      }
      if kind=="research"{sec("background",[Background])}
      sec("data-methods",if kind in ("systematic","scoping"){[Methods]}else{[Data and Methods]})
      sec("results",[Results]);sec("discussion-conclusion",[Discussion and Conclusion])
    }else{oni-run-in-headings(body,levels:(3,))}
    subsec(if named{"ai-methods"}else{"ai-methods-blind"},[AI use in methods])
    s("tables");s("figures")
  }
  let statement-headings=(("author-contributions","Author Contributions"),("conflicts","Competing Interests"),("ethics","Ethics Approval"),("data-availability","Data Availability"),("funding","Research Funding"),("acknowledgements","Acknowledgments"),("consent","Consent to Participate"),("consent-publication","Consent for Publication"))
  let fields()=if named{heading(numbering:none,outlined:false)[Submission Fields];identity();for (k,t) in statement-headings{if has(s(k)) or k in ("author-contributions","conflicts","ethics","data-availability","funding"){heading(level:2,numbering:none,outlined:false,t);if has(s(k)){s(k);parbreak()}}};sec("biography",[Author biography]);if has(g("word_count")){block([Word count: #g("word_count")])}}
  if mode=="fields"{title();fields();return}
  if mode=="cover"{title();if named{identity();sec("cover-letter",[Cover letter])}else{sec("cover-letter-blind",[Cover letter])};return}
  if mode=="supplement"{title();identity();sec("supplement",[Supplementary Material]);s("supplementary");sec("supplement-references",[Supplementary References]);return}
  if mode in ("figures","tables"){set heading(bookmarked:false,outlined:false);set footnote.entry(separator:none);capture({contents();render-appendix()},only:true);replay(if mode=="tables"{table}else{image});return}
  title();identity();abstract();pagebreak(weak:true)
  capture(contents());subsec("abbreviations",[Abbreviations]);subsec("notes",[Additional notes]);subsec("archival-sources",[Archival Sources]);refs();capture(render-appendix())
  replay(table);replay(image);sec("table-legends",[Additional Table Notes]);sec("figure-legends",[Additional Figure Captions])
  if mode=="complete"{if named{pagebreak(weak:true);fields()};sec("supplement",[Supplementary Material]);s("supplementary");sec("supplement-references",[Supplementary References]);sec(if named{"cover-letter"}else{"cover-letter-blind"},[Cover Letter])}
}
