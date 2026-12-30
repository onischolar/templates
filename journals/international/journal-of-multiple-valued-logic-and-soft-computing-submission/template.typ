#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let review=g("layout",d:"typeset")=="review"
  let base=if review{12pt}else{10pt}
  let lead=if review{15.6pt}else{3pt}
  let symbol(n) = {let j=n - 1; ("*","†","‡","¶","§","||","#").at(calc.rem(j,7))*(calc.floor(j/7)+1)}
  set page(width:if review{8.5in}else{152mm},height:if review{11in}else{228mm},margin:if review{1in}else{(x:22mm,y:24mm)},
    header:context{
      let n=counter(page).get().first()
      if not review and n>1{
        let short=if calc.rem(n,2)==1{g("short_title")}else if named{g("short_authors")}else{""}
        if calc.rem(n,2)==0{align(left,text(size:9pt,[#n #h(10pt)#smallcaps(text(size:8pt,short))]))}
        else{align(right,text(size:9pt,[#smallcaps(text(size:8pt,short))#h(10pt)#n]))}
      }
    },footer:context{let n=counter(page).get().first();if review or n==1{align(right,text(size:9pt,str(n)))}})
  set text(font:latin-serif,size:base,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:4.25mm,all:true),justify:true)
  set footnote(numbering:symbol)
  set heading(numbering:(..n)=>if n.pos().len()<=2{numbering("1.1.",..n)}else{none})
  show heading:set text(size:base,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:if review{15.6pt}else{13pt},below:if review{15.6pt}else{3pt},sticky:true)
  show heading.where(level:1):set block(above:if review{20.7pt}else{26pt},below:if review{15.6pt}else{13pt})
  show heading.where(level:1):upper
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  set figure.caption(separator:linebreak())
  show figure.where(kind:image):set figure(supplement:[FIGURE])
  show figure.where(kind:table):set figure(supplement:[TABLE])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:if review{12pt}else{8pt})
  show figure.caption:set par(first-line-indent:0pt,leading:if review{15.6pt}else{2pt},spacing:if review{15.6pt}else{2pt})
  set table(align:left+top,inset:3pt)
  show table:set text(size:if review{12pt}else{9pt})
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:if review{10pt}else{7.5pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show footnote.entry:e=>context if not query(<mvlsc-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<mvlsc-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("mvlsc-table-symbol")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let n=tc.get().first() - 1
          let mark=symbol(n+1)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<mvlsc-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<mvlsc-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,text(size:if review{10pt}else{7.5pt},[#super(e.mark) #e.body]))
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let head(t,v)=if has(v){heading(numbering:none,t);v}
  let title()=block(above:0pt,below:if review{15.6pt}else{18pt},align(center,text(size:if review{16pt}else{15pt},weight:"bold",meta.title)))
  let ident()=if named{
    set par(first-line-indent:0pt,leading:if review{15.6pt}else{2pt},spacing:if review{15.6pt}else{2pt})
    set align(center)
    for a in authors{
      block([#if review{strong(a.name)}else{smallcaps(text(size:10pt,a.name))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("fax",default:""),a.at("orcid",default:""),a.at("note",default:"")){
        if has(v){block(if review{v}else{text(size:7.5pt,style:"italic",v)})}
      }
      if a.at("corresponding",default:false){block(text(size:if review{10pt}else{7.5pt},[Corresponding author]))}
    }
    s("title-note");s("author-note");s("present-address")
  }
  let declarations()={
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none)[Acknowledgements]
      s("acknowledgements")
      if has(s("funding")){block([*Funding:* #s("funding")])}
    }
    let co=safe("competing-interests")
    if has(co){head([Conflict of interest],co)}else{head([Conflict of interest],safe("conflicts"))}
    head([Data availability statement],safe("data-availability"))
    head([Ethics approval],safe("ethics"))
    head([Patient consent],safe("consent"))
    head([Clinical trial registration],safe("registration"))
    head([Permission to reproduce material],safe("permission"))
    head([AI use statement],safe("ai-declaration"))
    if named and (has(s("credit")) or has(s("author-contributions"))){head([Author contributions],[#s("credit") #s("author-contributions")])}
  }
  let appendix()=if has(s("appendix")){
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:8pt,sticky:true,strong([Appendix #letter. #h.body]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let content()={s("body");s("tables");s("figures")}
  let collect(doc,images:true,tables:true,source-only:false)={
    show figure:f=>context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<mvlsc-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} supplied separately.]))}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<mvlsc-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table supplied separately.]))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<mvlsc-source-note>])}
        pdf.artifact(doc)
      }else{doc}
    }else{doc}
  }
  let art(kind)=context{
    let items=query(<mvlsc-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if i>0{pagebreak(weak:true)}
      if kind==table{
        if x.caption!=none or x.n!=none{block(width:100%,below:4pt,sticky:true,[*Table#if x.n!=none{[ #x.n]}.* #x.caption])}
        table-body(x.body)
      }else{
        figure(x.body,kind:kind,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:if review{12pt}else{8pt},leading:if review{15.6pt}else{2pt},entry-spacing:if review{15.6pt}else{2pt})}else{s("bib_manual")}
  }
  if mode=="title"{title();ident();declarations();return}
  if mode=="cover"{title();if named{s("cover-letter")};return}
  if mode=="supplement"{title();head([Supporting information],s("supplementary"));refs();return}
  if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    heading(numbering:none,if mode=="tables"{[Tables]}else{[Figures]})
    collect({content();appendix()},images:mode=="figures",tables:mode=="tables",source-only:true)
    art(if mode=="tables"{table}else{image})
    return
  }
  title()
  ident()
  if review and has(g("short_title")){block([*Abbreviated title:* #g("short_title")])}
  if has(s("abstract")){block(inset:if review{0pt}else{(x:7.62mm)},above:8pt,below:8pt,{set par(first-line-indent:0pt,leading:if review{15.6pt}else{2pt},spacing:if review{15.6pt}else{2pt});s("abstract")})}
  if meta.keywords_list.len()>0{block(inset:if review{0pt}else{(x:7.62mm)},above:4pt,text(size:if review{12pt}else{8pt},[Key words: #meta.keywords_list.join(", ")]))}
  content()
  appendix()
  head([Nomenclature],s("nomenclature"))
  declarations()
  if mode!="complete"{
    if has(s("supplementary")){block([Supporting information is supplied separately.])}
    if named and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
  refs()
  
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);head([Supporting information],s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);head([Cover letter],s("cover-letter"))}
  }
}
