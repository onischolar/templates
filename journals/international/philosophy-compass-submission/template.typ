#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set block(width:100%,sticky:true)
  set table(stroke:(x:none,y:.5pt),inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:8pt)
  set figure(gap:6pt)
  set footnote.entry(separator:none)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,{set par(first-line-indent:0pt);text(hyphenate:false,weight:"bold",meta.title)}))}
  let people()=if named{
    set par(first-line-indent:0pt)
    if has(g("short_title")){block([Running title: #g("short_title")])}
    let equal=authors.filter(a=>a.at("equal_contribution",default:false))
    let senior=authors.filter(a=>a.at("senior_author",default:false))
    for a in authors{
      block([#strong(a.name)#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if a in equal and a==equal.first(){footnote([#equal.map(a=>a.name).join(" and ") contributed equally.])}#if a in senior and a==senior.first(){footnote([#senior.map(a=>a.name).join(" and ") contributed as joint senior authors.])}])
      for u in aff(a){block(u)}
      for (k,label) in (("email","Email"),("orcid","ORCID"),("address","Address"),("phone","Telephone")){
        if has(a.at(k,default:"")){block([#label: #a.at(k)])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("author-note",[Author note])
  }
  let declarations()={
    if named{section("acknowledgements",[Acknowledgments]);section("funding",[Funding]);section("author-contributions",[Author contributions])}
    if has(safe("competing-interests")) or g("no_competing_interests",d:false){
      heading(numbering:none)[Conflict of interest]
      if has(safe("competing-interests")){safe("competing-interests");parbreak()}else{[The authors declare no conflict of interest.];parbreak()}
    }
    if has(safe("data-availability")){heading(numbering:none)[Data availability statement];safe("data-availability");parbreak()}
    if has(safe("ethics")){heading(numbering:none)[Ethics statement];safe("ethics");parbreak()}
    if has(safe("ai-declaration")){heading(numbering:none)[AI use declaration];safe("ai-declaration");parbreak()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);context block(width:100%,sticky:true,strong([Appendix #counter(heading).display("A"). #h.body]))}
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1)[Appendix]}
    c
  }
  let support()={set figure(numbering:"S1");section("supplementary",[Supporting information]);section("supporting-information",[Additional supporting information])}
  let capture(c,main:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let d=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:d.body,title:d.title,note:d.note,translated:d.translated,footnotes:d.footnotes))<phco-art>])
      if main{block(width:100%,above:6pt,below:6pt,emph(if n==none{[An item is supplied separately.]}else if f.kind==table{[Table #n appears after the references.]}else if mode=="complete"{[Figure #n appears below.]}else{[Figure #n is supplied separately.]}))}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<phco-art>#if main{block(emph[An unnumbered table appears after the references.])}])
    if main{c}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,list,enum,math.equation,ref,raw,quote,parbreak,pagebreak):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<phco-hide-note>])}
      pdf.artifact(c)
    }
  }
  show footnote.entry:e=>context{if not query(<phco-hide-note>).any(m=>m.value==e.note.location()) and not query(<phco-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(c)=context{
    let start=here()
    counter("phco-note").update(0)
    {
      show footnote:f=>{
        counter("phco-note").step()
        context{
          let n=counter("phco-note").get().first()-1
          let mark=("†","‡","§","¶").at(calc.rem(n,4))*(calc.floor(n/4)+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<phco-note>]
        }
      }
      c
    }
    context for m in query(selector(<phco-note>).after(start).before(here())){block([#super(m.value.mark) #m.value.body])}
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions}
    table-body(p.body)
    if not p.above{p.captions}
    if p.note!=none{p.note}
    p.footnotes
  }else{oni-figure-layout(p)})
  let captions(x,notes:true)={if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}])};if x.translated!=none{x.translated;parbreak()};if notes and x.note!=none{x.note;parbreak()}}
  let collected(kind,full:false)=context{
    for (i,x) in query(<phco-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if kind==table{captions(x,notes:false);table-body(x.body);if x.note!=none{x.note;parbreak()};x.footnotes}
      else if full{if i>0{pagebreak(weak:true)};align(center,x.body);captions(x);x.footnotes}
      else{captions(x);x.footnotes}
    }
  }
  let body()={s("body");s("tables");s("figures")}
  if mode=="title-page"{title();people();declarations();return}
  if mode=="cover"{if named{title();people();section("cover-letter",[Cover letter])};return}
  if mode=="appendix"{title();appendix();refs();return}
  if mode=="supplement"{title();support();refs();return}
  if mode=="figures"{set page(numbering:none);capture({s("abstract");body()});collected(image,full:true);return}
  if mode=="tables"{set page(numbering:none);capture({s("abstract");body()});collected(table,full:true);return}
  title();people()
  if has(s("abstract")){heading(numbering:none)[Abstract];capture(s("abstract"),main:true);parbreak()}
  if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join("; ")])}
  capture(body(),main:true)
  if named{declarations()}else{
    if has(safe("competing-interests")) or has(safe("data-availability")) or has(safe("ethics")) or has(safe("ai-declaration")){declarations()}
  }
  refs()
  collected(table,full:true)
  context if has(s("figure-legends")) or query(<phco-art>).any(m=>m.value.kind==image){heading(numbering:none)[Figure legends]}
  collected(image,full:mode=="complete");section("figure-legends",[Additional figure legends])
  if mode=="complete"{if has(s("appendix")){pagebreak(weak:true);appendix()};if has(s("supplementary")) or has(s("supporting-information")){pagebreak(weak:true);support()};if named{section("cover-letter",[Cover letter])}}
  else {if has(s("appendix")){block(emph[Appendices are supplied as separate files.])};if has(s("supplementary")) or has(s("supporting-information")){block(emph[Supporting information is supplied separately.])}}
}
