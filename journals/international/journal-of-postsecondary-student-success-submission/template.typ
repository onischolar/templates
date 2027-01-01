#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  let corr=authors.find(a=>a.at("corresponding",default:false))
  if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
  let rh=g("running_head")
  let short=upper(if has(rh){rh}else{meta.title})
  let cut=if short.clusters().len()<=50{short}else{short.clusters().slice(0,50).join("").replace(regex("\\s*[^\\s]+$"),"")}
  set page(paper:"us-letter",margin:1in,header-ascent:.5in,header:context {
    set text(font:latin-serif,size:12pt)
    grid(columns:(1fr,auto),column-gutter:1em,cut,counter(page).display())
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:.5in,justify:false)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    #emph(c.body)
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x:none,y:.5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<jpss-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("jpss-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        counter(footnote).update(n=>n - 1)
        context{
          let n=tc.get().first()
          let mark=numbering("a",n)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jpss-table-note>#super(mark)]

        }
      }
      body
    }
    context{
      let entries=query(<jpss-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}

    }
  }



  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(left,[#strong(p.number)#linebreak()#emph(p.title)]));if p.translated!=none{block(width:100%,align(left,p.translated))}}else{p.captions}}
    if p.above{captions;v(lead,weak:true)}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{v(lead,weak:true);captions}
    if p.note!=none{block(width:100%,align(left,p.note))}
    p.footnotes
  })
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let key(k)=if named and available(k){k}else{k+"-blind"}
  let title()=block(width:100%,sticky:true,align(center,strong(meta.title)))
  let author-details(a)={
    let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    (units+("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)).join(", ")
  }
  let title-declarations()=if named{
    if ("author-note","acknowledgements","conflicts","funding","author-contributions","biography").any(available) or g("no_conflict",d:false){
      heading(numbering:none)[Author Note]
      s("author-note")
    }
    sect("Acknowledgments","acknowledgements")
    if available("conflicts"){sect("Disclosure statement","conflicts")}
    else if g("no_conflict",d:false){heading(numbering:none)[Disclosure statement];[The authors declare no competing interests.];parbreak()}
    sect("Funding","funding")
    sect("Author contributions","author-contributions")
    sect("Author biographies","biography")
  }
  let declarations()={
    for (t,k) in (("Data availability statement","data-availability"),("Ethics statement","ethics"),("Consent","consent")){sect(t,key(k))}
    if not named{
      sect("Author contributions","author-contributions-blind")
    }
  }
  let front()={
    title()
    if named{
      for a in authors{
        block(width:100%,align(center,strong(a.name)))
        block(width:100%,align(center,author-details(a)))
        if a==corr{block(width:100%,align(center,[Corresponding author]))}
      }
      sect("Contact details","contact-details")
      title-declarations()
    }
  }
  let abstract-part()={
    if available("abstract"){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let source()={
    let body=s("body")
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let extra()=sect("Declaration of AI use",key("ai-declaration"))
    if stop==none{oni-run-in-headings(body,levels:(4,5));extra()}
    else{oni-run-in-headings(items.slice(0,stop).join(),levels:(4,5));extra();oni-run-in-headings(items.slice(stop).join(),levels:(4,5))}
    s("figures");s("tables")
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let top(x)=x.func()==heading and x.at("depth",default:1)==1
    let cuts=range(bits.len()).filter(i=>top(bits.at(i)))
    let count=calc.max(1,cuts.len())
    for i in range(count){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:bits.len())
      counter(heading).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set heading(numbering:none,supplement:[Appendix]);set figure(numbering:n=>letter+str(n));set math.equation(numbering:n=>"("+letter+str(n)+")")
        let hd=heading(numbering:none,[Appendix#if count>1{[ #letter]}])
        if cuts.len()==0{hd}else{
          let h=bits.at(cuts.at(i));let lab=h.at("label",default:none)
          if lab!=none{[#hd#lab]}else{hd}
          align(center,strong(h.body))
        }
        for (j,x) in bits.slice(start,end).enumerate(){if cuts.len()==0 or start+j!=cuts.at(i){x}}
      }
    }
  }
  let supplement()={
    heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");sect("Supplementary captions","supplementary-caption")
  }
  let cover()=if named{
    title();sect("Cover letter","cover-letter")
  }
  if mode=="title"{front();return}
  if mode=="cover"{cover();return}
  if mode=="supplement"{title();supplement();return}
  if named{front();pagebreak(weak:true)}
  abstract-part();pagebreak(weak:true);title()
  source();sect("Notes","notes");declarations();refs();appendix()
  sect("Additional figure captions","figure-legends");sect("Additional table notes","table-legends")
  if available("supplement") or available("supplementary-caption"){
    if mode=="complete"{pagebreak(weak:true);supplement()}else{block([Supplementary material is supplied separately.])}
  }
  if named and available("cover-letter"){
    if mode=="complete"{pagebreak(weak:true);cover()}else{block([The cover letter accompanies the submission separately.])}
  }
}
