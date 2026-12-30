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
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  set table(stroke:(x:none,y:.5pt),inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,spacing:4pt,leading:4pt)
  set figure(gap:6pt)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let title()=if has(meta.title){
    block(width:100%,below:12pt,sticky:true,align(left,text(size:14pt,weight:"bold",[#meta.title#if has(safe("title-note")){footnote(numbering:n=>"*",safe("title-note"))}])))
  }
  let people()=if named{
    if has(g("running_title")){block([Running head: #g("running_title")])}
    for a in authors{
      block(strong(a.name))
      for u in aff(a){block(u)}
      for (k,label) in (("email","Email"),("phone","Telephone"),("fax","Fax"),("address","Address"),("present_address","Present address"),("orcid","ORCID")){
        if has(a.at(k,default:"")){block([#label: #a.at(k)])}
      }
    }
    for (k,label) in (("correspondence_address","Correspondence address"),("telephone","Telephone"),("fax","Fax")){if has(g(k)){block([#label: #g(k)])}}
    section("author-note",[Author note])
  }
  let keywords()=if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.sorted(key:k=>lower(k)).join("; ")])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")) or has(s("supplementary")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,strong([Appendix #counter(heading).display("A"). #h.body]))
    if has(s("appendix")){
      let c=s("appendix")
      if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1)[Appendix]}
      c
    }
    if has(s("supplementary")){heading(level:1)[Supplementary material];s("supplementary")}
  }
  let capture(c,main:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let d=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:d.body,title:d.title,note:d.note,translated:d.translated,footnotes:d.footnotes))<ijcscl-art>])
      if main{block(width:100%,above:6pt,below:6pt,emph(if n==none{[An item is supplied separately.]}else if f.kind==table{[Table #n is supplied separately.]}else{[Figure #n is supplied separately.]}))}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<ijcscl-art>#if main{block(emph[An unnumbered table is supplied separately.])}])
    if main{c}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,list,enum,math.equation,ref,raw,quote,parbreak,pagebreak):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<ijcscl-hide-note>])}
      pdf.artifact(c)
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{
    if not query(<ijcscl-hide-note>).any(m=>m.value==e.note.location()) and not query(<ijcscl-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<ijcscl-endnote>).any(m=>m.value.loc==e.note.location()){e}
  }
  let endnotes(c)={
    show footnote:f=>{
      counter("ijcscl-note").step()
      context{
        let n=counter("ijcscl-note").get().first()
        [#super(str(n))#metadata((n:n,loc:f.location(),body:f.body))<ijcscl-endnote>]
      }
    }
    c
  }
  let list-notes()=context{
    let notes=query(<ijcscl-endnote>).map(m=>m.value)
    if notes.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes]
      for n in notes{block([#super(str(n.n)) #n.body])}
      if has(s("notes")){s("notes");parbreak()}
    }
  }
  let table-body(c)=context{
    let start=here()
    counter("ijcscl-tab-note").update(0)
    {
      show footnote:f=>{
        counter("ijcscl-tab-note").step()
        context{
          let mark=numbering("a",counter("ijcscl-tab-note").get().first())
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<ijcscl-table-note>]
        }
      }
      c
    }
    context for m in query(selector(<ijcscl-table-note>).after(start).before(here())){block([#super(m.value.mark) #m.value.body])}
  }
  let captions(x,notes:true)={if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}])};if x.translated!=none{x.translated;parbreak()};if notes and x.note!=none{x.note;parbreak()}}
  let collected(kind,full:false)=context{
    for (i,x) in query(<ijcscl-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if full{
        if i>0 and kind==image{pagebreak(weak:true)}
        if kind==image{align(center,x.body);captions(x);x.footnotes}
        else{captions(x,notes:false);table-body(x.body);if x.note!=none{x.note;parbreak()};x.footnotes}
      }else{captions(x,notes:kind==image);if kind==image{x.footnotes}}
    }
  }
  let body()={s("body");s("tables");s("figures");appendix()}
  if mode=="title-page"{title();people();keywords();return}
  if mode in ("figures","tables"){set page(numbering:none);set footnote.entry(separator:none);capture({s("abstract");body()});collected(if mode=="figures"{image}else{table},full:true);return}
  title()
  people()
  if has(s("abstract")){heading(numbering:none)[Abstract];endnotes(capture(s("abstract"),main:true));parbreak()}
  keywords()
  endnotes(capture(body(),main:true))
  list-notes()
  if named{section("acknowledgements",[Acknowledgments]);section("funding",[Funding]);section("author-contributions",[Author contributions])}
  if has(safe("competing-interests")){heading(numbering:none)[Competing interests];safe("competing-interests");parbreak()}
  if has(safe("data-availability")){heading(numbering:none)[Data availability];safe("data-availability");parbreak()}
  refs()
  context if has(s("figure-legends")) or query(<ijcscl-art>).any(m=>m.value.kind==image){heading(numbering:none)[Figure legends]}
  collected(image,full:mode=="complete");section("figure-legends",[Additional figure legends])
  context if has(s("table-captions")) or query(<ijcscl-art>).any(m=>m.value.kind==table){heading(numbering:none)[Table captions]}
  collected(table,full:mode=="complete");section("table-captions",[Additional table captions])
}
