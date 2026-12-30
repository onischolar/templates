#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let supplement-only=mode=="supplement"
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let places=authors.map(aff).flatten().dedup()
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  let equal=authors.filter(a=>a.at("equal_contribution",default:false))
  let senior=authors.filter(a=>a.at("senior_author",default:false))
  let moves=authors.filter(a=>has(a.at("present_address",default:"")))
  let lead=authors.filter(a=>a.at("lead_contact",default:false))
  let eq-n=places.len()+1
  let senior-n=eq-n+if equal.len()>0{1}else{0}
  let lead-n=senior-n+if senior.len()>0{1}else{0}
  let addr(a)=lead-n+(if lead.len()>0{1}else{0})+moves.position(b=>a==b)
  let marks(a)={
    let m=aff(a).map(u=>str(places.position(v=>u==v)+1))
    if a in equal{m.push(str(eq-n))}
    if a in senior{m.push(str(senior-n))}
    if a in lead{m.push(str(lead-n))}
    if a in moves{m.push(str(addr(a)))}
    m.join(",")
  }
  set document(title:meta.title, author:if supplement-only{()}else{authors.map(a=>a.name)})
  set page(paper:"a4",margin:1in,numbering:if supplement-only or mode in ("cover","figures"){none}else{"1"},number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  let line-on=g("line_numbers",d:false) and mode in ("main","complete")
  set par.line(numbering:if line-on{"1"}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:18pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:10pt,justify:false)
  set table(stroke:(x:none,y:.5pt),fill:none,inset:4pt,align:left+top)
  show table.cell:set text(weight:"regular")
  show table:it=>{show strong:x=>x.body;it}
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:6pt)
  set figure(gap:8pt)
  let section(k,label,required:false)=if required or has(s(k)){heading(numbering:none,label);if has(s(k)){s(k);parbreak()}}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,strong(meta.title))}
  let people()=if named{
    if authors.len()>0{
      block(authors.map(a=>[#a.name#if marks(a)!=""{[,];super(marks(a))}#if a in corr{[ #("*"*(corr.position(b=>a==b)+1))]}]).join(", "))
      for (i,u) in places.enumerate(){block([#super(str(i+1)) #u])}
      if equal.len()>0{block([#super(str(eq-n)) These authors contributed equally.])}
      if senior.len()>0{block([#super(str(senior-n)) Senior author#(if senior.len()>1{"s"}else{""}).])}
      if lead.len()>0{block([#super(str(lead-n)) Lead contact#(if lead.len()>1{"s"}else{""}): #lead.map(a=>a.name).join(", ")])}
      for a in moves{block([#super(str(addr(a))) Present address: #a.present_address])}
      for (i,a) in corr.enumerate(){block([#("*"*(i+1)) Correspondence: #a.name#if has(a.at("email",default:"")){[ (#a.email)]}])}
    }
    section("author-note",[Author notes])
  }
  let front()={title();people()}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[#strong[Appendix #counter(heading).display("A"). #h.body]])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1)[Appendix]}
    c
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    section("supplementary",[Supplemental information])
    section("supplementary-notes",[Supplemental notes])
    section("supplementary-references",[Supplemental references])
    if supplement-only{refs()}
  }
  let capture(c,main:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let d=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:d.body,title:d.title,note:d.note,translated:d.translated,footnotes:d.footnotes))<innovation-art>])
      if main{block(width:100%,above:6pt,below:6pt,emph(if f.kind==table{[Table #n appears at the end of the manuscript.]}else{[Figure #n is submitted separately.]}))}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<innovation-art>#if main{block([An unnumbered table appears at the end of the manuscript.])}])
    if main{c}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,list,enum,math.equation,ref,raw,quote,parbreak,pagebreak):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<innovation-hide-note>])}
      pdf.artifact(c)
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<innovation-hide-note>).any(m=>m.value==e.note.location()) and not query(<innovation-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(c)=context{
    let start=here()
    counter("innovation-tab-note").update(0)
    {
      show footnote:f=>{
        counter("innovation-tab-note").step()
        context{
          let mark=numbering("a",counter("innovation-tab-note").get().first())
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<innovation-table-note>]
        }
      }
      c
    }
    context for m in query(selector(<innovation-table-note>).after(start).before(here())){block([#super(m.value.mark) #m.value.body])}
  }
  let captions(x,notes:true)={if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}])};if x.translated!=none{x.translated;parbreak()};if notes and x.note!=none{x.note;parbreak()}}
  let collected(kind,images:false)=context{
    for (i,x) in query(<innovation-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if images {if i>0{pagebreak(weak:true)};align(center,x.body);captions(x);x.footnotes}
      else if kind==table {captions(x,notes:false);table-body(x.body);if x.note!=none{x.note;parbreak()};x.footnotes}
      else {captions(x);x.footnotes}
    }
  }
  let declarations()={
    if named{section("consortia",[Consortia]);section("acknowledgements",[Acknowledgments]);section("funding",[Funding]);section("author-contributions",[Author contributions]);section("lead-contact",[Lead contact])}
    heading(numbering:none)[Declaration of interests]
    let coi=s(if named{"competing-interests"}else{"competing-interests-blind"})
    if has(coi){coi;parbreak()}else if g("no_competing_interests",d:false){[The authors declare no competing interests.];parbreak()}
    section("supplemental-description",[Supplemental information])
    if mode=="main" and (has(s("supplementary")) or has(s("supplementary-notes")) or has(s("supplementary-references"))){block(emph[Supplemental information is supplied separately.])}
    section("web-resources",[Web resources])
  }
  let contents()={s("body");s("tables");s("figures");appendix()}
  if mode=="supplement"{supplement();return}
  if mode=="cover"{if named{title();people();section("cover-letter",[Cover letter])};return}
  if mode=="figures"{set footnote.entry(separator:none);capture({s("abstract");contents()});collected(image,images:true);return}
  front()
  if has(s("abstract")){heading(numbering:none)[Abstract];if mode=="main"{capture(s("abstract"),main:true)}else{s("abstract")};parbreak()}
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  if mode=="complete"{show:oni-figures;contents()}else{capture(contents(),main:true)}
  refs();declarations()
  if mode=="main"{
    context if has(s("figure-legends")) or query(<innovation-art>).any(m=>m.value.kind==image){
      heading(numbering:none)[Figure titles and legends]
    }
    collected(image);section("figure-legends",[Additional figure legends]);collected(table)
  }
  else {
    section("figure-legends",[Additional figure legends])
    if has(s("supplementary")) or has(s("supplementary-notes")) or has(s("supplementary-references")){pagebreak(weak:true);set page(numbering:none);supplement()}
    if named{section("cover-letter",[Cover letter])}
  }
}
