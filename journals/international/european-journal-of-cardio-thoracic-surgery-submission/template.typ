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
  let pt=int(g("font_size",d:"12"))*1pt
  let lead=pt*1.3
  let separate=g("figure_placement",d:"inline")=="separate" and mode!="complete"
  let single=1.8pt
  
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:6pt) if main and g("line_numbers",d:true)
  set text(font:(g("font_family",d:"Arial"),)+latin-sans,size:pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set text(size:pt,weight:"bold")
  show heading.where(level:1):set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2): h=>block(width:100%,above:lead,below:lead,sticky:true,{set text(size:pt,weight:"bold",style:"italic");set par(first-line-indent:0pt,leading:lead,spacing:0pt);h.body})
  show heading.where(level:3):set text(size:pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:pt,weight:"bold")
  set math.equation(numbering:"(1)")
  show figure: set block(above:6pt,below:6pt)
  show raw.where(block:true):set block(above:6pt,below:6pt)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:0pt)
  set table(align:left+top,inset:4pt)
  set table.header(repeat:false)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:0pt)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:0pt)
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,{set text(size:14pt,weight:"bold");set par(first-line-indent:0pt,leading:lead,justify:false);meta.title})}
  let identity()=if named{
    let correspondent=au.find(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if correspondent==none{correspondent=au.find(a=>has(a.at("email",default:"")))}
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#a.name#if a==correspondent{text("*")}#if units.len()>0{[: #units.join("; ")]}#if has(a.at("email",default:"")){[; #a.email]}#if has(a.at("address",default:"")){[; #a.address]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}#if has(a.at("present_address",default:"")){[; present address: #a.present_address]}#if a==correspondent{[ (Correspondence)]}])
      if named{for (label,k) in (("Department","department"),("Location","location"),("Telephone","phone"),("Author note","note")){let v=a.at(k,default:"");if has(v){block([#label: #v])}}}
    }
    s("author-details")
    

    
  }
  let abstract()={
    let parts=(("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))) or has(s(if named{"trial-registration"}else{"trial-registration-blind"})){
      heading(numbering:none,outlined:false)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,lab) in parts {if has(s(k)){block(width:100%,[#strong(lab): #s(k)])}}
      if has(s(if named{"trial-registration"}else{"trial-registration-blind"})){block(width:100%,[#strong[Trial registration:] #s(if named{"trial-registration"}else{"trial-registration-blind"})])}
    }
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}

  }
  let graph()=if has(s("graphical-abstract")) or has(safe("graphical-abstract-caption")){
    heading(numbering:none,outlined:false)[Graphical abstract]
    {set figure(numbering:none);s("graphical-abstract")}
    if has(safe("graphical-abstract-caption")){safe("graphical-abstract-caption");parbreak()}
    counter(figure.where(kind:image)).update(0)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}else if has(s("bib_manual")){s("bib_manual")}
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
  let caption(p)=if p.number!=none{block(width:100%,sticky:true,[#strong(p.number)#if p.kind==table{[.]} #p.title]);p.translated}else{p.captions}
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
    show figure.where(kind:image):set figure(alt:"Figure supplied separately") if separate or only
    show figure.where(kind:table):set figure(alt:"Table supplied separately")
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<export-art>])
      if not only{block(width:100%,align(center,if f.kind==table{[See Table #n.]}else{[Figure #n is supplied separately.]}))}
    }
    show figure.where(kind:image):f=>context{
      if separate or only{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:image,n:n,supplement:[Fig.],body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<export-art>])
        if not only{block([Figure #n is supplied separately.])}
      }else{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let body=if p==none{f.body}else{p.body}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let number=if n==none{none}else{[#f.supplement #n]}
        pdf.artifact([#metadata((kind:image,n:number,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<inline-art>])
        if number!=none{block(width:100%,sticky:true,strong(number))}
        body
      }
    }
    show image:i=>if separate or only{pdf.artifact([#metadata((kind:image,n:none,supplement:[Fig.],body:i,title:none,note:none,translated:none,footnotes:none))<export-art>#if not only{block([Uncaptioned illustration supplied separately.])}])}else{i}
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<export-art>])
      if not only{pdf.artifact(block([Table follows the figure legends.]))}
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
      if x.title!=none{block(width:100%,below:6pt,sticky:true,[#strong[#if x.kind==table{[Table]}else{[Fig.]} #x.n]#if x.kind==table{[.]} #x.title])}
      if x.kind==table{table-body(x.body,note:x.note)}else{align(center,x.body);source(x.note)}
      x.translated;x.footnotes
    }
  }
  let figure-legends()=context{
    let figs=query(<export-art>).map(m=>m.value).filter(x=>x.kind==image)
    let inline=query(<inline-art>).map(m=>m.value)
    if figs.len()+inline.len()>0{heading(numbering:none)[Figure legends];for x in inline{block([#strong(x.n) #x.title]);source(x.note);x.translated;x.footnotes};for x in figs{
      if x.n!=none{block([#strong[Fig. #x.n] #x.title])}else if x.title!=none{block(x.title)}
      source(x.note);x.translated;x.footnotes
    }}
    sec("figure-legends",[Additional figure legends]);sec("video-legends",[Video legends])
  }
  let subsec(k,h)=if has(s(k)){heading(level:2,numbering:none,outlined:false,h);s(k);parbreak()}
  let contents()={
    sec("introduction",[Introduction])
    sec("methods",[Methods])
    subsec(if named{"ethics"}else{"ethics-blind"},[Ethics approval])
    subsec(if named{"consent"}else{"consent-blind"},[Informed consent])
    let ai()=subsec(if named{"ai-methods"}else{"ai-methods-blind"},[AI use in methods])
    if has(s("methods")){ai()}
    sec("results",[Results])
    let b=s("body")
    let parts=if has(b){b.at("children",default:(b,))}else{()}
    let mi=parts.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("methods","materials and methods","patients and methods","methodology"))
    let stop=if mi==none{parts.len()}else{let k=parts.slice(mi+1).position(x=>x.func()==heading and x.at("depth",default:1)==1);if k==none{parts.len()}else{mi+1+k}}
    for (i,x) in parts.enumerate(){if not has(s("methods")) and i==stop{ai()};x}
    if not has(s("methods")) and stop==parts.len(){ai()}
    sec("discussion",[Discussion]);sec("conclusion",[Conclusion])
    s("tables");s("figures")
  }
  let declarations()={
    sec(if named{"acknowledgements"}else{"acknowledgements-blind"},[Acknowledgement])
    let pairs=(("funding",[Funding statement]),("conflicts",[Conflict of interest statement]),("author-contributions",[Author contribution statement]),("data-availability",[Data availability statement]))
    if named or pairs.any(x=>has(safe(x.first()))){
      heading(numbering:none,outlined:false)[Statements and Declarations]
      for (k,h) in pairs{if named or has(safe(k)){heading(level:2,numbering:none,outlined:false,h);if has(safe(k)){safe(k);parbreak()}}}
    }
  }
  let front()={title();identity();if has(safe("author-note")){footnote(numbering:n=>"")[#safe("author-note")]};if has(g("word_count")){block([Word count: #g("word_count")])}}
  if mode=="fields"{front();return}
  if mode=="graphical-abstract"{graph();return}
  if mode=="supplement"{front();heading(numbering:none)[Supplementary information];block([European Journal of Cardio-Thoracic Surgery]);set figure(numbering:"S1");sec("supplement",[Supplementary material]);s("supplementary");sec("supplement-references",[Supplementary references]);if has(s("bibliography")) or has(s("bib_manual")){refs()};return}
  if mode=="figures"{set heading(bookmarked:false,outlined:false);set footnote.entry(separator:none);capture({contents();render-appendix()},only:true);replay(image);return}
  front();graph();abstract();counter(footnote).update(0)
  capture({contents();render-appendix()});subsec("abbreviations",[Abbreviations]);subsec("notes",[Additional notes]);subsec("archival-sources",[Archival sources])
  declarations();figure-legends();replay(table);sec("table-legends",[Additional table notes]);refs()
  if mode=="complete"{if has(s("supplement")) or has(s("supplementary")){pagebreak(weak:true);heading(numbering:none)[Supplementary information];counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);{set figure(numbering:"S1");sec("supplement",[Supplementary material]);s("supplementary")};sec("supplement-references",[Supplementary references])}}
  else if has(s("supplement")) or has(s("supplementary")) or has(s("supplement-references")){block([Supplementary information is supplied separately.])}
}
