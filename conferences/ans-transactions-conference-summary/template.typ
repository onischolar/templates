#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  let unit-mark(i)=if all-units.len()<=3{("*","†","‡").at(i)}else{str(i+1)}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(top:1in,bottom:1in,left:.75in,right:.75in),columns:2)
  set columns(gutter:.25in)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:.25in,all:true),leading:1.5pt,spacing:1.5pt)
  set heading(numbering:none)
  show heading:set text(size:10pt)
  show heading:it=>block(width:100%,above:11.5pt,below:11.5pt,sticky:true,{
    set text(size:10pt)
    set par(first-line-indent:0pt,justify:false)
    if it.level==1{align(left,strong(upper(it.body)))}
    else if it.level==2{strong(it.body)}
    else{emph(it.body)}
  })
  set math.equation(numbering:"(1)")
  show math.equation:set block(above:11.5pt,below:11.5pt)
  show:oni-figures.with(layout:p=>{
    let captions={p.words;p.captions}
    if p.above{captions;p.body}else{p.body;captions}
    if p.note!=none{block(above:.35em,align(left,text(size:10pt,p.note)))}
    // Notes in the floated table are collected in the same numbered endnote list.
  })
  show figure.where(kind:table):set figure(numbering:"I",supplement:[TABLE])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(left)

  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let note-counter=counter("ans-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:it=>context{
    note-counter.step()
    context{
      let i=note-counter.get().first()
      [#metadata((index:i,body:it.body))<ans-note>#link(label("ans-note-"+str(i)),super(str(i)))]
    }
  }
  let endnotes()=context{
    let entries=query(<ans-note>).map(e=>e.value)
    if entries.len()>0 or has(s("endnotes")){
      heading(numbering:none)[Endnotes]
      for e in entries{
        block(width:100%,[#metadata(none)#label("ans-note-"+str(e.index))#super(str(e.index)) #e.body])
      }
      s("endnotes")
    }
  }
  let front()=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,spacing:1.5pt)
    set align(center)
    if has(meta.title){block(width:100%,text(size:10pt,weight:"bold",meta.title));v(11.5pt)}
    if named and authors.len()>0{
        authors.map(a=>[#a.name#if all-units.len()>1 and units(a).len()>0{super(units(a).map(u=>unit-mark(all-units.position(x=>x==u))).join(","))}]).join(", ")
        v(11.5pt)
        for (i,u) in all-units.enumerate(){
          let emails=authors.filter(a=>u in units(a)).map(a=>a.at("email",default:"")).filter(has).dedup()
          block(width:100%,emph([#if all-units.len()>1{super(unit-mark(i));[ ]}#u#if emails.len()>0{[, ];emails.join(", ")}]))
        }
        for a in authors.filter(a=>units(a).len()==0 and has(a.at("email",default:""))){block(width:100%,emph(a.email))}
    }
  })
  place(top,scope:"parent",float:true,clearance:11.5pt,front())
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let body=s("body")
  if has(s("abstract")){
    if has(body){
      let parts=if body.has("children"){body.children}else{(body,)}
      let first=parts.position(e=>e.func()==heading and e.at("depth",default:1)==1)
      if first!=none and parts.at(first).body.has("text") and lower(parts.at(first).body.text)=="introduction"{
        parts.slice(0,first+1).join()
        s("abstract")
        parts.slice(first+1).join()
      }else{
        heading(numbering:none)[Introduction]
        s("abstract")
        body
      }
    }else{
      heading(numbering:none)[Introduction]
      s("abstract")
    }
  }else{body}
  if meta.at("document_part",default:"submission")=="complete" and meta.keywords_list.len()>0{
    block(width:100%,above:6pt,below:6pt,[Keywords: #meta.keywords_list.join(", ")])
  }
  s("tables");s("figures")
  if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  let appendix()={
    if has(s("appendix")){
      let mat=s("appendix")
      let parts=if mat.has("children"){mat.children}else{(mat,)}
      let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count){
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
        let letter=numbering("A",i+1)
        counter(math.equation).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        {
          set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          show figure.where(kind:table):set figure(numbering:n=>letter+"."+numbering("I",n))
          show figure.where(kind:image):set figure(numbering:n=>letter+"."+str(n))
          show heading.where(level:1):it=>block(width:100%,above:11.5pt,below:11.5pt,sticky:true,text(size:10pt,weight:"bold",[APPENDIX#if count>1{[ ];letter}: #upper(it.body)]))
          if cuts.len()==0{heading(level:1)[Additional material]}
          parts.slice(start,end).join()
        }
      }
    }
  }
  appendix()
  sec("nomenclature",[Nomenclature])
  endnotes()
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:.25in)}else{s("bib_manual")}
  }
  sec("supplementary",[Supplementary material])
}
