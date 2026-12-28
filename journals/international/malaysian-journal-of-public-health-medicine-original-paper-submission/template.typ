#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=1.5pt
  let ms=meta.lang_code=="ms"
  let l(en,malay)=if ms{malay}else{en}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:none)
  set text(font:("Trebuchet MS",)+latin-sans,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"regular")
  show heading.where(level:1):h=>context block(width:100%,above:5pt,below:lead,sticky:true,align(left,strong(upper([#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#h.body]))))
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):h=>context block(width:100%,above:5pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#if h.level==2{strong(h.body)}else if h.level>=4{emph(h.body)}else{h.body}]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Figure],[Rajah]))
  show figure.where(kind:table):set figure(supplement:l([Table],[Jadual]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none)
  show footnote:f=>[#h(0.15em);(#l([Note:],[Nota:]) #f.body)]
  show footnote.entry:none
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,align(left,text(size:14pt,weight:"bold",upper(value))))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{l([The authors declare no competing interests.],[Pengarang mengisytiharkan tiada konflik kepentingan.])}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{l([No funding was received.],[Tiada pembiayaan diterima.])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([References],[Rujukan]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let ai-note=if not named{s("ai-declaration-blind")}else{s("ai-declaration")}
  let ai-value=if has(ai-note){ai-note}else if g("ai_status")=="none"{l([No AI tools were used.],[Tiada alat AI digunakan.])}
  let title-page()={
    title()
    if named{
      for a in authors{
        a.name
        if units(a).len()>0{[ — #units(a).join([; ])]}
        parbreak()
      }
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair(l([Corresponding author],[Pengarang koresponden]),a.name);pair(l([Email],[E-mel]),a.at("email",default:""))}
      pair(l([Address],[Alamat]),g("correspondence_address"))
      pair(l([Telephone],[Telefon]),g("correspondence_phone"))
      if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair(l([Email],[E-mel]),g("correspondence_email"))}
      field(l([Additional author contacts],[Maklumat hubungan pengarang]),s("author-contacts"))
    }
  }
  let abstracts()={
    let keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion")
    if keys.any(k=>has(s(k))){
      heading(numbering:none,l([Abstract],[Abstrak]))
      keys.filter(k=>has(s(k))).map(s).join([ ])
      parbreak()
    }
    if meta.keywords_list.len()>0{pair(l([Keywords],[Kata kunci]),meta.keywords_list.join("; "))}
    let en=keys.map(k=>if k=="abstract"{"abstract-en"}else{k.replace("abstract-","abstract-en-")})
    if en.any(k=>has(s(k))){
      set text(lang:"en")
      heading(numbering:none,[Abstract (English)])
      en.filter(k=>has(s(k))).map(s).join([ ])
      parbreak()
    }
  }
  let sections()={
    set par(first-line-indent:1em,spacing:lead)
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=((l([Introduction],[Pengenalan]),"introduction",(l([Introduction],[Pengenalan]),)),(l([Material and Methods],[Metodologi]),"methods",([Patients and Methods],[Materials and Methods],l([Material and Methods],[Metodologi]),l([Methods],[Kaedah]),[Method])),(l([Results],[Keputusan]),"results",(l([Results],[Keputusan]),)),(l([Discussion],[Perbincangan]),"discussion",(l([Discussion],[Perbincangan]),)),(l([Limitations of the Study],[Batasan kajian]),"limitations",(l([Limitations of the Study],[Batasan kajian]),[Study Limitations],[Limitations])),(l([Conclusion],[Kesimpulan]),"conclusion",(l([Conclusion],[Kesimpulan]),l([Conclusions],[Kesimpulan]))))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let disclosures()={
      field(l([Ethical approval],[Kelulusan etika]),s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)
      field(l([Informed consent],[Persetujuan termaklum]),s(if meta.is_blind{"consent-blind"}else{"consent"}),level:2)
      field(l([Statistics],[Statistik]),s("statistics"),level:2)
      field(l([AI in the research],[Penggunaan AI dalam penyelidikan]),s(if meta.is_blind{"ai-methods-blind"}else{"ai-methods"}),level:2)
      pair(l([Trial registration],[Pendaftaran percubaan]),g("trial_registration"))
    }
    let method-end=if idx.at(1)!=none {
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for i in range(2){
      if idx.at(i)==none and has(s(groups.at(i).at(1))){
        field(groups.at(i).first(),s(groups.at(i).at(1)))
        if i==1{disclosures()}
      }
    }
    let emitted=()
    for (i,e) in nodes.enumerate(){
      if method-end==i{disclosures()}
      let group=idx.position(v=>v==i)
      if group!=none and group>2{
        for n in range(2,group){if idx.at(n)==none and n not in emitted{field(groups.at(n).first(),s(groups.at(n).at(1)));emitted.push(n)}}
      }
      e
      if i in idx {s(groups.at(idx.position(v=>v==i)).at(1));parbreak()}
    }
    parbreak()
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){disclosures()}
    for i in range(2,groups.len()){
      if idx.at(i)==none and i not in emitted{field(groups.at(i).first(),s(groups.at(i).at(1)))}
    }
  }
  let supplement(appendix-only:false)={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[ #l([Appendix],[Lampiran]) #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:l([Appendix],[Lampiran]))
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1){heading[#l([Appendix],[Lampiran])]}
      for e in nodes{
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          set figure(numbering:n=>numbering("A.1",letter,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
    if not appendix-only{field(l([Supplementary material],[Bahan tambahan]),s("supplementary"))}
  }
  let stored-figure(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((n:n,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<mj-image>])
    block(above:4pt,below:4pt)[#l([Figure],[Rajah]) #n #l([appears after the references.],[dipaparkan selepas rujukan.])]
  }
  let print-images()=context{
    for p in query(<mj-image>).map(m=>m.value){
      block(above:5pt,below:lead,sticky:true)[#align(center,p.body)]
      if p.title!=none{block(width:100%,above:3pt)[*#l([Figure],[Rajah]) #p.n.* #p.title]}
      if p.translated!=none{p.translated}
      if p.note!=none{p.note}
      p.footnotes
      parbreak()
    }
  }
  if mode=="title-page"{title-page()}
  else{
    title-page()
    let abs=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-en").any(k=>has(s(k)))
    if named and authors.len()>0 and abs{pagebreak(weak:true)}
    abstracts()
    {
      show figure.where(kind:image):stored-figure
      sections()
      s("tables")
      s("figures")
      supplement()
    }
    if named{field(l([Acknowledgments],[Penghargaan]),s("acknowledgements"));field(l([Funding],[Pembiayaan]),fund);field(l([Author contributions],[Sumbangan pengarang]),s("author-contributions"))}
    field(l([Competing interests],[Konflik kepentingan]),conflict-value)
    field(l([AI disclosure],[Pengisytiharan penggunaan AI]),ai-value)
    field(l([Data availability],[Ketersediaan data]),s(if named{"data-availability"}else{"data-availability-blind"}))
    refs()
    print-images()
    field(l([Figure legends],[Keterangan rajah]),s("figure-legends"))
  }
}
