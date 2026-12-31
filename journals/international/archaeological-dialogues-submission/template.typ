#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(if meta.is_blind and k in ("conflicts","data-availability","ai-declaration"){k+"-blind"}else{k},default:none)
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind and mode in ("main","complete","title")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:31.2pt,sticky:true)
  set figure(gap:6pt,supplement:[Figure],numbering:"1")
  set table(align:left+top,inset:5pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(separator:none)
  show footnote.entry:none
  let note-counter=counter("ard-endnote")
  show footnote:f=>context{
    note-counter.step()
    context{let n=note-counter.get().first();[#super(str(n))#metadata((n:n,body:f.body))<ard-note>]}
  }
  let head(t)=heading(numbering:none,t)
  let section(t,k)=if has(s(k)){head(t);s(k)}
  let title()=if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
  let identity()=if named{
    for a in people{
      block(strong(a.name))
      let units=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Telephone",a.at("phone",default:"")),("Present address",a.at("present_address",default:""))){if has(v){block([#lab: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    s("contact-details")
  }
  let titlepage()={
    title();identity()
    if named{
      section("Acknowledgements","acknowledgements");section("Funding statement","funding")
      head([Competing interests]);s("conflicts")
      section("Author biographies","biography");section("AI disclosure","ai-declaration")
    }
  }
  let abstract()={section("Abstract","abstract");if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);head([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let raw-contents()={s("body");s("figures");s("tables");if has(s("appendix")){head([Appendix]);s("appendix")}}
  let anchor(n)=label("ard-caption-"+str(n))
  let capture(x,source-only:false)={
    show figure:f=>context{
      let p=oni-parts(f)
      if p!=none and f.kind in (image,table){
        pdf.artifact([#metadata((origin:f.location(),kind:f.kind,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<ard-art>])
        if not source-only{context{
          let n=query(<ard-art>).position(m=>m.value.origin==f.location())
          if n!=none{block([Figure #(n+1) is supplied separately.])}
        }}
      }else if not source-only{f}
    }
    show table:t=>context{
      let origin=here()
      pdf.artifact([#metadata((origin:origin,kind:table,body:t,title:none,note:none,translated:none,footnotes:[]))<ard-art>])
      if not source-only{context{
        let n=query(<ard-art>).position(m=>m.value.origin==origin)
        block([Figure #if n!=none{n+1} is supplied separately.])
      }}
    }
    if source-only{
      show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
      set heading(bookmarked:false,outlined:false)
      show image:none
      show footnote:none
      x
    }else{x}
  }
  show ref:r=>context{
    let el=r.element
    if el!=none and el.func()==figure{
      let n=query(<ard-art>).position(m=>m.value.origin==el.location())
      if n!=none{link(anchor(n+1),[#if r.supplement!=none{[Figure ]}#(n+1)])}else{r}
    }else{r}
  }
  let alt-text(c)=if c!=none{
    if c.func()==image{(c.at("alt",default:none),)}
    else{let p=c.at("children",default:());if c.has("body"){p.push(c.body)};p.map(alt-text).flatten()}
  }else{()}
  let table-body(content)=context{
    let start=here()
    counter("ard-table-note").update(0)
    {
      show footnote:f=>{counter("ard-table-note").step();context{let n=numbering("a",counter("ard-table-note").get().first());[#super(n)#metadata((n:n,body:f.body))<ard-table-note>]}}
      content
    }
    context for x in query(selector(<ard-table-note>).after(start).before(here())){block([#super(x.value.n) #x.value.body])}
  }
  let art(show-bodies:false,selected:false)=context{
    let all=query(<ard-art>).map(m=>m.value)
    let index=calc.max(0,int(calc.floor(g("display_index",d:0))))
    let rows=all.enumerate().filter(z=>not selected or index==0 or z.first()+1==index)
    for (j,z) in rows.enumerate(){
      let (k,x)=z
      if show-bodies and j>0{pagebreak(weak:true)}
      pdf.artifact([#metadata(none)#anchor(k+1)])
      block(width:100%,sticky:true,[#strong[Figure #(k+1).] #if x.title!=none{x.title}])
      if show-bodies{if x.kind==table{table-body(x.body)}else{align(center,x.body)}}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      let alt=alt-text(x.body).filter(has).dedup()
      if alt.len()>0 and x.kind==image{block([Alt text: #alt.join("; ")])}
    }
  }
  let notes()=context{
    let entries=query(<ard-note>).map(m=>m.value)
    if entries.len()>0 or has(s("endnotes")){
      pagebreak(weak:true);head([Notes])
      for x in entries{block([#x.n. #x.body])}
      s("endnotes")
    }
  }
  if mode=="title"{titlepage();return}
  let supplemental()={set figure(numbering:"S1");s("supplementary")}
  if mode=="supplement"{title();supplemental();return}
  if mode in ("artwork","legends"){
    capture(raw-contents(),source-only:true)
    if mode=="legends"{head([Figure captions]);s("figure-legends")}
    art(show-bodies:mode=="artwork",selected:mode=="artwork")
    return
  }
  if named and (people.len()>0 or has(s("biography")) or has(s("acknowledgements"))){titlepage();pagebreak(weak:true)}
  title();abstract()
  capture(raw-contents())
  section("Data availability","data-availability")
  if meta.is_blind{section("Competing interests","conflicts");section("AI disclosure","ai-declaration")}
  notes();refs()
  if mode=="complete"{
    pagebreak(weak:true);art(show-bodies:true);section("Additional figure captions","figure-legends");if has(s("supplementary")){head([Supplementary material]);supplemental()}
  }else{
    context if query(<ard-art>).len()>0 or has(s("figure-legends")){pagebreak(weak:true);head([Figure captions]);s("figure-legends");art()}
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
  }
}
