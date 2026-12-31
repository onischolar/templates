#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:1in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular",style:"normal")
  show heading.where(level:1):set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>upper(h.body)
  show heading.where(level:3):h=>emph([#h.body. ])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)")
  let sec(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:lead,align(left,{set par(first-line-indent:0pt);strong(meta.title)}))
  let identity()=if named{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    for a in people{
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      block([#a.name#if units.len()>0{[, #units.join("; ")]}])
      let v=("department","address","location","email","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has).dedup()
      if v.len()>0{block(v.join("; "))}
    }
    let a=people.find(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if a==none{a=people.find(a=>has(a.at("email",default:"")))}
    if a!=none{block([Correspondence: #a.name, #a.email])}
    sec("Contact details","contact-details");sec("Author note","author-note")
  }
  let abstract()={sec("Abstract","abstract");if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}}
  let notes=counter("pmer-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:none
  show footnote:f=>context{
    notes.step()
    context{let n=notes.get().first();[#metadata((n:n,body:f.body))<pmer-note>#link(label("pmer-note-"+str(n)),super(str(n)))]}
  }
  let print-notes(include-manual:true)=context{
    let rows=query(<pmer-note>).map(m=>m.value)
    if rows.len()>0 or (include-manual and present("notes")){
      heading(numbering:none)[Endnotes]
      for n in rows{block([#metadata(none)#label("pmer-note-"+str(n.n))#super(str(n.n)) #n.body])}
      if include-manual{s("notes")}
    }
  }
  let alts(x)={
    if x==none{return ()}
    if x.func()==image{return (x.at("alt",default:none),)}
    let c=x.at("children",default:())
    if x.has("body"){c.push(x.body)}
    c.map(alts).flatten()
  }
  let descriptions(x,t)=alts(x).filter(a=>has(a) and a!=number-text(t) and a!="Description not supplied.").dedup()
  let alt-line(a)=block([*Alt text:* #if a.len()>0{a.join("; ")}else{[Alternative description is required, distinct from the caption.]}])
  let capture(content,only:false)={
    show figure.where(kind:image):set figure(alt:"Illustration supplied separately")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let b=if p==none{f.body}else{p.body}
        let t=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let a=descriptions(b,t)
        pdf.artifact([#metadata((kind:f.kind,n:n,body:b,title:t,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:a))<pmer-art>])
        if not only{
          block([#f.supplement #n is not permitted in the submission; retained in the complete working manuscript.])
          
        }
      }else if not only{f}
    }
    show image:i=>{
      let a=descriptions(i,none)
      pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none,alt:a))<pmer-art>])
      if not only{block([An uncaptioned illustration is not permitted in the submission; retained in the complete working manuscript.]);}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<pmer-art>#if not only{block([An uncaptioned table is not permitted in the submission; retained in the complete working manuscript.])}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,line,rect,pagebreak):none
      show footnote:none
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind)=context{
    for (i,r) in query(<pmer-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if kind==table{
        if r.n!=none{block(sticky:true,[Table #r.n. #r.title])}
        r.body
      }else if r.n==none{align(center,r.body)}else{
        set figure(numbering:_=>r.n,alt:if r.alt.len()>0{r.alt.join("; ")}else{"Figure "+str(r.n)})
        oni-figure(r.body,kind:image,caption:r.title)
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let ack-note()=if named and (present("acknowledgements") or present("funding")){
    footnote({s("acknowledgements");if present("funding"){parbreak();s("funding")}})
  }
  let append-ack(c)={
    if not named or not (present("acknowledgements") or present("funding")){return c}
    if not has(c){return ack-note()}
    let parts=c.at("children",default:(c,))
    let candidates=range(parts.len()).filter(i=>parts.at(i).func() in (text,strong,emph,link,ref))
    if candidates.len()==0{c;ack-note()}else{
      let i=candidates.last()
      parts.slice(0,i+1).join();ack-note();parts.slice(i+1).join()
    }
  }
  let prose(c)={
    if c==none{return []}
    if c.func() in (list,enum){return c.children.map(i=>prose(i.body)).join(parbreak())}
    if c.func() in (list.item,enum.item){return prose(c.body)+parbreak()}
    if c.has("children"){return c.children.map(prose).join()}
    c
  }
  let flow(c)={
    let doc=oni-run-in-headings(c,levels:(3,))
    let parts=doc.at("children",default:(doc,))
    let i=0
    while i < parts.len(){
      let part=parts.at(i)
      if part.func()==heading and part.at("depth",default:1)==3 {
        let j=range(i+1,parts.len()).find(k=>parts.at(k).func() in (parbreak,heading))
        let end=if j==none{parts.len()}else{j}
        {set par(first-line-indent:0pt);parts.slice(i,end).join();parbreak()}
        i=end
        if i < parts.len() and parts.at(i).func()==parbreak{i+=1}
      } else {part;i+=1}
    }
  }
  let appendix()=if present("appendix"){context{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):set heading(numbering:"A")
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=if mode=="complete"{s("appendix")}else{prose(s("appendix"))};if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]};flow(c)
  }}
  let body()={abstract();if mode=="complete"{flow(s("body"))}else{flow(prose(s("body")))};s("figures");s("tables");appendix()}
  let declarations()={
    sec("Competing interests",safe("conflicts"));sec("Ethics",safe("ethics"));sec("Data availability",safe("data-availability"));sec("Author contributions",safe("author-contributions"));sec("AI disclosure",safe("ai-use"))
  }
  let refs()={
    if mode=="complete" and present("bibliography"){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else if present("bib_manual"){heading(numbering:none)[Author-supplied references];s("bib_manual")}
  }
  if mode=="figures"{capture(body(),only:true);replay(image);print-notes(include-manual:false);return}
  if mode=="tables"{capture(body(),only:true);replay(table);print-notes(include-manual:false);return}
  if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");s("supplementary");return}
  title();identity()
  if mode=="title"{abstract();return}
  if mode=="cover"{heading(numbering:none)[Cover letter];s(safe("cover-letter"));return}
  if mode=="complete"{
    show:oni-figures.with(layout:p=>if p.kind==image{
      if p.above{p.captions;p.body}else{p.body;p.captions}
      alt-line(descriptions(p.body,p.title));if p.note!=none{block(p.note)};p.footnotes
    }else{oni-figure-layout(p)})
    body()
  }else{capture(body())}
  if named{sec("Acknowledgements","acknowledgements");sec("Funding","funding")}
  declarations();print-notes();refs()
  sec("Additional figure captions","figure-legends");sec("Additional table notes","table-legends");sec("Supplementary note","supplementary-note")
  if mode=="complete"{if present("supplement") or present("supplementary"){heading(numbering:none)[Supplementary material];s("supplement");s("supplementary")};if present(safe("cover-letter")){pagebreak(weak:true);heading(numbering:none)[Cover letter];s(safe("cover-letter"))}}
  else{if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])};if present(safe("cover-letter")){block([Cover letter is supplied separately.])}}
}
