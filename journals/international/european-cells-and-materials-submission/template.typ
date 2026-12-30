#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let revised=mode=="revision"
  let full=mode=="complete"
  let safe(k)=s(if named{k}else{k+"-blind"})
  let head(label,v,required:false)=if required or has(v){heading(numbering:none,label);v;parbreak()}
  let pair(label,v)=if has(v){block([*#label:* #v])}
  let units(x)=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=a.map(units).flatten().dedup()
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v==u)+1)).join(",")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(x:54pt,y:72pt),numbering:"1")
  set text(font:latin-serif,size:10.5pt,lang:"en",region:if g("us_english")=="us"{"US"}else{"GB"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:3.78pt,spacing:3.78pt)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n)}else{numbering("1.1.1",..n)})
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3):set text(size:10.5pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:10.5pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right,supplement:[Eqn.])
  set figure(gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,spacing:2.5pt,leading:2.5pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set text(weight:"bold")
  set table(inset:4pt)
  show table:set text(font:("Palatino Linotype","TeX Gyre Pagella")+latin-serif,size:9pt)
  show table:set par(first-line-indent:0pt,spacing:2.5pt,leading:2.5pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show regex("[!-~]{55,}"):x=>x.text.clusters().chunks(10).map(v=>v.join("")).join(sym.zws)
  let title()={
    block(above:0pt,below:12pt,sticky:true,align(left,text(size:18pt,weight:"bold",meta.title)))
    if g("us_english")=="us"{block([Please publish in US English])}
  }
  let title-page()={
    block(above:0pt,below:12pt,emph(g("article_type",d:"Original Research")))
    title()
    if named{
      block(above:0pt,below:12pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:3pt)
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      for x in a{
        let vals=(x.at("email",default:""),x.at("address",default:""),x.at("present_address",default:""),x.at("orcid",default:""),x.at("note",default:"")).filter(has)
        if vals.len()>0{pair(if x.at("corresponding",default:false){[*Correspondence* #x.name]}else{[#x.name]},vals.join("; "))}
      }
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("telephone"))
      pair([Fax],g("fax"))
      pair([Equal contribution],g("equal_contribution"))
      s("title-note");s("author-note")
    }
    pair([Running title],g("running_title"))
  }
  let abstract()={
    let parts=((([Background]),"abstract-background"),(([Methods]),"abstract-methods"),(([Results]),"abstract-results"),(([Conclusions]),"abstract-conclusions"))
    if has(s("abstract")) or parts.any(((_,k))=>has(s(k))){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      s("abstract")
      for (t,k) in (([Background],"abstract-background"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions")){
        if has(s(k)){pair(t,s(k))}
      }
      parbreak()
    }
    if meta.keywords_list.len()>0{heading(numbering:none)[Keywords];block(meta.keywords_list.join("; "))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:3.78pt,entry-spacing:3.78pt)}else{s("bib_manual")}
  }
  let decl()={
    head([Availability of Data and Materials],safe("data-availability"))
    if named{head([Author Contributions],s("author-contributions"))}
    head([Declaration of AI and AI-assisted Technologies],safe("ai-declaration"))
    head([Ethics Approval and Consent to Participate],[#safe("ethics") #safe("consent")],required:true)
    if named{head([Acknowledgment],s("acknowledgements"),required:true)}
    head([Funding],safe("funding"),required:true)
    head([Conflict of Interest],safe("competing-interests"),required:true)
  }
  let item(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let data=(kind:f.kind,n:n,supp:f.supplement,body:if p==none{f.body}else{p.body},title:if p!=none{p.title}else if f.caption!=none{f.caption.body},translated:if p!=none{p.translated},note:if p!=none{p.note},footnotes:if p!=none{p.footnotes})
    pdf.artifact([#metadata(data)<ecm-art>])
  }
  let collect(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      item(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(above:6pt,below:6pt,[#f.supplement #n is supplied separately.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supp:none,body:t,title:none,translated:none,note:none,footnotes:none))<ecm-art>#if not source-only{block([This table is supplied separately.])}])
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ecm-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if not query(<ecm-hidden-note>).any(x=>x.value==e.note.location()){e}
  let replay(kind,legend:false)=context for (i,p) in query(<ecm-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
    if i>0 and not legend{pagebreak(weak:true)}
    let cap=if has(p.title) or has(p.n){block(width:100%,sticky:kind==table)[#strong[#p.supp #p.n.] #p.title]}
    if kind==table{cap;if not legend{p.body}}else{if not legend{align(center,p.body)};cap}
    p.translated;p.note;p.footnotes
  }
  let main-body()={s("body");s("tables");s("figures");head([Appendix],s("appendix"))}
  if mode=="title-page"{title-page();return}
  if mode=="cover-letter"{title();if named{head([Letter of Submission],s("cover-letter"));a.map(x=>x.name).join(", ")};return}
  if mode=="supplement"{title();head([Supplementary Material],s("supplementary"));head([Graphical abstract],s("graphical-abstract"));refs();return}
  if mode in ("tables","figures"){
    title()
    collect({abstract();main-body()},source-only:true)
    replay(if mode=="tables"{table}else{image})
    if mode=="figures"{head([Figure legends],s("figure-legends"))}
    return
  }
  if named and (a.len()>0 or has(s("title-note")) or has(s("author-note")) or has(g("correspondence_address")) or has(g("telephone")) or has(g("fax")) or has(g("equal_contribution"))){title-page();if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}}
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true)
  title()
  if revised{collect({abstract();main-body()})}else{abstract();main-body()}
  head([List of Abbreviations],s("abbreviations"))
  if full{head([Supplementary Material],s("supplementary"));head([Graphical abstract],s("graphical-abstract"))}
  else{
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if has(s("graphical-abstract")){block([The graphical abstract is supplied separately for the accepted manuscript.])}
  }
  decl()
  refs()
  if revised{context if query(<ecm-art>).any(m=>m.value.kind==image){heading(numbering:none)[Figure legends];replay(image,legend:true)}}
  head([Figure legends],s("figure-legends"))
  if named and has(s("cover-letter")){
    if full{pagebreak(weak:true);head([Letter of Submission],s("cover-letter"))}else{block([The letter of submission is supplied separately.])}
  }
}
