#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(x:36pt))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"NZ",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:13pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:1pt,spacing:2pt,first-line-indent:0pt)
  set footnote.entry(gap:3pt,clearance:8pt)
  set figure(gap:3.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set align(center)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1pt,spacing:2pt)
  set table(align:center+horizon,inset:(x:6pt,y:3pt),stroke:(x,y)=>if y==0{(top:.25pt,bottom:.25pt)}else{none})
  show table.cell:set text(size:11pt)
  show table.cell:set par(leading:1pt,spacing:1pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right+horizon)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:e=>context{if not query(<ajl-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here();let tc=counter("ajl-table-note");tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{let mark=numbering("1",tc.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ajl-table-note>#super(mark)]}
      }
      body
    }
    context{
      let rows=query(<ajl-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in rows{block(width:100%,above:2pt,text(size:7pt,[#super(e.mark) #e.body]))}
      if rows.len()>0{counter(footnote).update(n=>n - rows.len())}
    }
  }
  show:oni-figures.with(layout:p=>{
    let caption={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(center,text(size:11pt,[#p.number. #p.title])));if p.translated!=none{block(width:100%,align(center,p.translated))}}else{p.captions}}
    if p.above{caption;v(3pt,weak:true)}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{v(3pt,weak:true);caption}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let units(v)=v.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
  let title()={
    block(width:100%,above:12pt,below:12pt,align(center,text(size:17pt,weight:"bold",meta.title)))
    for (i,person) in a.enumerate(){
      if i>0{v(3pt)}
      block(width:100%,align(center,text(size:13pt,person.name)))
      if units(person).len()>0{block(width:100%,align(center,units(person).join(", ")))}
      let details=("department","address","location","email","orcid").map(k=>person.at(k,default:"")).filter(has)
      if details.len()>0{block(width:100%,align(center,text(size:11pt,details.join("; "))))}
      if has(person.at("present_address",default:"")){block(width:100%,align(center,[Present address: #person.present_address]))}
      if has(person.at("note",default:"")){block(person.note)}
    }
  }
  let key(k)=if named and available(k){k}else{k+"-blind"}
  let part(t,k)=if available(k){parbreak();v(8pt,weak:true);[#strong([#t.]) #s(k)];parbreak()}
  let abstract()=if available("abstract"){
    block(width:100%,above:18pt,below:12pt,{
      set text(size:12pt);set par(first-line-indent:0pt,leading:1.8pt,spacing:4pt)
      [#strong[Abstract.] #s("abstract")]
    })
  }
  let frontnotes()={
    let content=[]
    if has(g("msc_primary")) or has(g("msc_secondary")){
      content += [#emph[Mathematics Subject Classification:] #if has(g("msc_primary")){[Primary #g("msc_primary")]}#if has(g("msc_secondary")){[; Secondary #g("msc_secondary")]}.#linebreak()]
    }
    if meta.keywords_list.len()>0{content += [#emph[Key words and phrases:] #meta.keywords_list.join(", ").#linebreak()]}
    if named and available("author-note"){content += s("author-note")}
    if has(content){footnote(numbering:n=>"*",content);counter(footnote).update(0)}
  }
  let post-address()=if named{part("Author homepages","author-homepages");part("Contact details","contact-details")}
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:.25in)}else{s("bib_manual")}
  }
  let run-body(input)=if has(input){input}
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:bits.len())
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set heading(numbering:none,supplement:[Appendix]);set figure(numbering:n=>letter+str(n));set math.equation(numbering:n=>"("+letter+str(n)+")")
        if cuts.len()==0{heading[Appendix #letter]}else{
          let hd=bits.at(cuts.at(i));let lab=hd.at("label",default:none);let h=heading[Appendix #letter. #hd.body]
          if lab!=none{[#h#lab]}else{h}
        }
        range(start,stop).filter(j=>cuts.len()==0 or j!=cuts.at(i)).map(j=>bits.at(j)).join()
      }
    }
  }
  let supplement()={
    block(width:100%,align(center,strong[Supplementary material]))
    set figure(numbering:"S1");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    s("supplement");part("Supplementary captions","supplementary-caption")
  }
  if mode=="supplement"{title();supplement();return}
  title();frontnotes();abstract()
  run-body(s("body"));s("figures");s("tables");appendix();part("Additional notes","notes")
  part("Additional figure captions","figure-legends");part("Additional table notes","table-legends")
  if named{part("Acknowledgments","acknowledgements")}
  part("AI use",key("ai-declaration"))
  if named{part("Funding statement","funding")}
  for (t,k) in (("Competing interests","conflicts"),("Data availability statement","data-availability"),("Ethics","ethics"),("Consent","consent")){part(t,key(k))}
  if named{part("Author contributions","author-contributions")}
  refs();post-address()
  if available("supplement") or available("supplementary-caption"){
    if mode=="complete"{pagebreak(weak:true);supplement()}else{block([Supplementary material is supplied separately.])}
  }
}
