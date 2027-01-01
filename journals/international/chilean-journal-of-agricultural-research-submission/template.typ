#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Calibri Light",)+latin-sans,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:9pt)
  set par.line(numbering:if m("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},number-margin:left,number-align:right,number-clearance:8pt,numbering-scope:"document")
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:16pt,below:8pt,sticky:true)
  show heading.where(level:1):it=>align(center,upper(it.body))
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:entry=>context {if not query(<cjar-table-note-source>).any(v=>v.value==entry.note.location()){entry}}
  let field(label,value,level:2)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let lab=numbering(f.numbering,n)
    pdf.artifact([#metadata((kind:f.kind,lab:lab,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<cjar-art>])
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,lab:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<cjar-art>])
  let replay(kind)=context{
    let items=query(<cjar-art>).map(x=>x.value).filter(v=>v.kind==kind)
    for (i,item) in items.enumerate(){
      let cap=if item.lab!=none{block(width:100%,sticky:kind==table,[#strong[#item.supplement #item.lab.] #if has(item.title){item.title}])}
      if kind==table{
        let ctr=counter("cjar-table-note-"+str(i))
        ctr.update(0)
        {
          show footnote:n=>context{
            ctr.step()
            context {
              let k=ctr.get().first()
              [#metadata(n.location())<cjar-table-note-source>#metadata((group:i,index:k,body:n.body))<cjar-note>#super(str(k))]
            }
          }
          cap
          item.body
          if has(item.translated){item.translated}
          if has(item.note){item.note}
          if has(item.footnotes){item.footnotes}
        }
        context {
          for n in query(<cjar-note>).map(v=>v.value).filter(v=>v.group==i){
            block(width:100%)[#super(str(n.index)) #n.body]
          }
        }
      }else{
        block(width:100%,sticky:true,align(center,item.body))
        cap
        if has(item.translated){item.translated}
        if has(item.note){item.note}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())],supplement:[Appendix])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context align(center,[Appendix #counter(heading).display("A") #it.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if has(m("title")){block(width:100%,sticky:true,align(center,strong(m("title"))))}
  if not blind and people.len()>0{
    block(width:100%,sticky:true,align(center,strong(people.map(a=>[
      #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}
    ]).join(", "))))
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in people.filter(a=>a.at("corresponding",default:false)){
      if has(a.at("email",default:"")){[*Corresponding author:* #a.email];parbreak()}
    }
  }
  field([Abstract],s("abstract"),level:1)
  let keys=m("keywords_list",default:()).sorted()
  if keys.len()>0{block(width:100%)[*Key words:* #keys.join(", ")]}
  {
    show figure:f=>if f.kind in (image,table){record(f)}else{f}
    show table:record-table
    s("body")
    s("tables")
    s("figures")
    appendix()
  }
  if not blind{
    field([Author contribution],s("author-contributions"))
    if has(s("acknowledgements")) or has(s("funding")){
      heading(level:2,numbering:none)[Acknowledgements]
      if has(s("acknowledgements")){s("acknowledgements");parbreak()}
      if has(s("funding")){s("funding");parbreak()}
    }
  }
  field([Conflict of interest],s(if blind{"conflict-of-interest-blind"}else{"conflict-of-interest"}))
  field([AI declaration],s("ai-disclosure"))
  if has(s("bibliography")){
    heading(level:2,numbering:none)[References]
    render-bib(s("bibliography"),size:11pt,leading:8pt,entry-spacing:8pt,hanging-indent:0.25in)
  }
  context {
    if query(<cjar-art>).len()>0 {
      pagebreak(weak:true)
      set par.line(numbering:none)
      replay(table)
      replay(image)
    }
  }
}
