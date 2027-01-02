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
  let run=if has(g("short_title")){g("short_title")}else{meta.title}
  let arun=if not named{""}else if has(g("short_author")){g("short_author")}else{a.map(v=>v.name).join(", ",last:" and ")}
  set page(width:486pt,height:720pt,margin:(inside:59.8pt,outside:67.2pt,top:62.5pt,bottom:83.5pt),header-ascent:20pt,header:context{
    let n=counter(page).get().first()
    if n==1{text(size:8pt,emph[The Review of Symbolic Logic])}
    else if calc.even(n){grid(columns:(auto,1fr),align:(left,center),text(size:11pt,str(n)),text(size:8pt,upper(arun)))}
    else{grid(columns:(1fr,auto),align:(center,right),text(size:8pt,upper(run)),text(size:11pt,str(n)))}
  },footer:context{if counter(page).get().first()==1{align(center,text(size:11pt)[1])}})
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:(amount:10pt,all:true),justify:true)
  let hnum(..n)=if n.pos().len()==1{[§#numbering("1.",..n.pos())]}else if n.pos().len()<=5{numbering("1.1.",..n.pos())}else{none}
  set heading(numbering:hnum)
  let htext(h)=context{
    set text(size:10pt,weight:"regular",style:"normal")
    let n=if h.numbering==none{none}else{counter(heading).at(h.location())}
    let txt=[#if n!=none{numbering(h.numbering,..n) } #h.body.]
    if h.level==1{strong(txt)}else if h.level==2{strong(emph(txt))}else if h.level==3{emph(txt)}else{txt}
  }
  show heading.where(level:1):it=>htext(it)+h(5pt)
  show heading.where(level:2):it=>htext(it)+h(5pt)
  show heading.where(level:3):it=>htext(it)+h(5pt)
  show heading.where(level:4):it=>htext(it)+h(5pt)
  show heading.where(level:5):it=>htext(it)+h(5pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:1pt,spacing:2pt,first-line-indent:0pt)
  set footnote.entry(gap:3pt,clearance:8pt)
  set figure(gap:3.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1pt,spacing:2pt)
  set table(align:center+horizon,inset:(x:6pt,y:3pt),stroke:(x,y)=>if y==0{(top:.25pt,bottom:.25pt)}else{none})
  show table.cell:set text(size:9pt)
  show table.cell:set par(leading:1pt,spacing:1pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:left+horizon)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:e=>context{if not query(<rsl-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here();let tc=counter("rsl-table-note");tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{let mark=numbering("1",tc.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<rsl-table-note>#super(mark)]}
      }
      body
    }
    context{
      let rows=query(<rsl-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in rows{block(width:100%,above:2pt,text(size:7pt,[#super(e.mark) #e.body]))}
      if rows.len()>0{counter(footnote).update(n=>n - rows.len())}
    }
  }
  show:oni-figures.with(layout:p=>{
    let caption={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(center,text(size:9pt,[#p.number. #p.title])));if p.translated!=none{block(width:100%,align(center,p.translated))}}else{p.captions}}
    if p.above{caption;v(3pt,weak:true)}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{v(3pt,weak:true);caption}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let units(v)=v.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
  let title()={
    v(31pt)
    block(width:100%,above:7pt,below:8.5pt,align(center,text(size:12pt,hyphenate:false,upper(meta.title))))
    for (i,person) in a.enumerate(){
      if i>0 and i==a.len()-1{block(width:100%,align(center,[and]))}
      block(width:100%,align(center,text(size:10pt,upper(person.name))))
      if units(person).len()>0{block(width:100%,align(center,units(person).join(", ")))}
      v(6pt)
    }
  }
  let key(k)=if named and available(k){k}else{k+"-blind"}
  let part(t,k)=if available(k){parbreak();v(8pt,weak:true);[#strong([#t.]) #s(k)];parbreak()}
  let abstract()=if available("abstract"){
    block(width:100%,above:18pt,below:12pt,{
      set text(size:9pt);set par(first-line-indent:9pt,leading:2pt,spacing:0pt)
      [#strong[Abstract] #s("abstract")]
    })
  }
  let frontnotes()={
    let content=[]
    if has(g("msc_primary")) or has(g("msc_secondary")){
      content += [#emph[Mathematics Subject Classification:] #if has(g("msc_primary")){[Primary #g("msc_primary")]}#if has(g("msc_secondary")){[; Secondary #g("msc_secondary")]}.#linebreak()]
    }
    if meta.keywords_list.len()>0{content += [#emph[Key words and phrases:] #meta.keywords_list.join(", ").#linebreak()]}
    if named and available("author-note"){content += s("author-note")}
    if has(content){footnote(numbering:n=>"",content);counter(footnote).update(0)}
  }
  let post-address()=if named{
    for v in a{
      block(width:100%,above:9pt,{
        set text(size:9pt);set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
        for u in units(v){block(upper(u))}
        for k in ("department","address","location"){if has(v.at(k,default:"")){block(upper(v.at(k)))}}
        if has(v.at("email",default:"")){block([#emph[E-mail:] #v.email])}
        if has(v.at("orcid",default:"")){block([ORCID: #v.orcid])}
      })
    }
    part("Author homepages","author-homepages")
    part("Contact details","contact-details")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    v(14pt);block(width:100%,sticky:true,align(center,[BIBLIOGRAPHY]))
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:0pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
  let run-body(input)={
    if not has(input){return}
    let parts=input.at("children",default:(input,))
    let out=()
    for x in parts{
      if x.func()==heading and x.at("depth",default:1)==1{out.push(v(12pt,weak:true))}
      out.push(x)
    }
    oni-run-in-headings(out.join(),levels:(1,2,3,4,5))
  }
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
        oni-run-in-headings(range(start,stop).filter(j=>cuts.len()==0 or j!=cuts.at(i)).map(j=>bits.at(j)).join(),levels:(1,2,3,4,5))
      }
    }
  }
  let supplement()={
    block(width:100%,align(center,strong[Supplementary material]))
    set figure(numbering:"S1");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    s("supplement");part("Supplementary captions","supplementary-caption")
  }
  let cover()=if named{title();part("Cover letter","cover-letter")}
  if mode=="title"{title();frontnotes();abstract();post-address();return}
  if mode=="supplement"{title();supplement();return}
  if mode=="cover"{cover();return}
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
  if named and available("cover-letter"){
    if mode=="complete"{pagebreak(weak:true);cover()}else{block([The cover letter accompanies the submission separately.])}
  }
}
