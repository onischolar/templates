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
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(top:.5in,bottom:1in,left:.75in,right:.75in),columns:1)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:5pt)
  set heading(numbering:none)
  show heading:set text(size:10pt)
  show heading:it=>block(width:100%,above:11.5pt,below:11.5pt,sticky:true,{
    set text(size:10pt)
    set par(first-line-indent:0pt,justify:false)
    if it.level==1{align(center,strong(upper(it.body)))}
    else if it.level==2{strong(it.body)}
    else{pad(left:.25in,strong(it.body))}
  })
  set math.equation(numbering:"(1)")
  show math.equation:set block(above:11.5pt,below:11.5pt)
  show:oni-figures.with(layout:p=>{
    let captions={p.words;p.captions}
    if p.above{captions;p.body}else{p.body;captions}
    if p.note!=none{block(above:.35em,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  show figure.where(kind:table):set figure(numbering:"1",supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let front()=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,spacing:1.5pt)
    set align(center)
    v(90pt)
    if has(meta.title){block(width:100%,text(size:12pt,weight:"bold",meta.title));v(11.5pt)}
    if named and authors.len()>0{
        authors.map(a=>[#a.name#if all-units.len()>1 and units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}]).join(", ")
        v(11.5pt)
        for (i,u) in all-units.enumerate(){
          let emails=authors.filter(a=>u in units(a)).map(a=>a.at("email",default:"")).filter(has).dedup()
          block(width:100%,below:6pt,[
            #if all-units.len()>1{super(str(i+1))}#u
            #for e in emails{linebreak();[Email: #e]}
          ])
        }
        for a in authors.filter(a=>units(a).len()==0 and has(a.at("email",default:""))){block(width:100%,[Email: #a.email])}
    }
    if named and has(meta.at("contact_phone",default:"")){block(width:100%,[Phone: #meta.contact_phone])}
  })
  front()
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  if has(s("abstract")){
    heading(numbering:none)[Abstract]
    block(width:100%,{set par(justify:false,first-line-indent:0pt);align(center,s("abstract"))})
  }
  if meta.keywords_list.len()>0{
    block(width:100%,above:11.5pt,below:6pt,align(center,[Keywords: #meta.keywords_list.join(", ")]))
  }
  s("body");s("tables");s("figures")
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
        let letter=numbering("I",i+1)
        {
          set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
          show heading.where(level:1):it=>block(width:100%,above:11.5pt,below:11.5pt,sticky:true,align(center,text(size:10pt,weight:"bold",[APPENDIX #letter: #upper(it.body)])))
          if cuts.len()==0{heading(level:1)[Additional material]}
          parts.slice(start,end).join()
        }
      }
    }
  }
  sec("nomenclature",[Nomenclature])
  sec("endnotes",[Endnotes])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:.25in)}else{s("bib_manual")}
  }
  appendix()
  sec("supplementary",[Supplementary material])
}
