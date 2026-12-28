#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named = not meta.is_blind and (mode in ("title","complete","cover","manuscript"))
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:6):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(numbering:"1",gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let abs()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let author-block()=if named{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (lab,val) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(val){block([#lab: #val])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    
    sect("Contact details","contact-details")
    sect("Author note","author-note")
  }
  let declarations()=if named{
    sect("Acknowledgments","acknowledgements")
    sect("Author contributions","author-contributions")
    let fields=(("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding","funding"),("Data availability","data-availability"),("AI use declaration","ai-declaration"))
    if fields.any(x=>available(x.at(1))){
      heading(numbering:none)[Statements and Declarations]
      for (lab,k) in fields{if available(k){heading(level:2,numbering:none,lab);s(k);parbreak()}}
    }
  }
  let titlepage()={
    title()
    author-block()
    abs()
    declarations()
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let appendix()={
    if not available("appendix"){return}
    let raw=s("appendix")
    let items=if raw.has("children"){raw.children}else{(raw,)}
    let starts=range(items.len()).filter(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:items.len())
      if i>0{pagebreak(weak:true)}
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,{
          strong(if starts.len() <= 1{[Appendix]}else{[Appendix #letter]})
          if h.body!=[Appendix]{linebreak();strong(h.body)}
        }))
        show figure.where(kind:table):set figure(numbering:n=>letter+str(n))
        show figure.where(kind:image):set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>"("+letter+str(n)+")")
        if starts.len()==0{heading(level:1,[Appendix])}
        flow(items.slice(start,stop).join())
      }
    }
  }
  let note-counter=counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:n=>context{
    note-counter.step()
    context{
      let i=note-counter.get().first()
      [#metadata((index:i,body:n.body))<endnote-record>#link(label("endnote-"+str(i)),super(str(i)))]
    }
  }
  let endnotes(include-manual:true)=context{
    let notes=query(<endnote-record>).map(x=>x.value)
    if notes.len()>0 or (include-manual and available("notes")){
      pagebreak(weak:true)
      heading(numbering:none)[Endnotes]
      for n in notes{
        block(width:100%,[#metadata(none)#label("endnote-"+str(n.index)) #super(str(n.index)) #n.body])
      }
      if include-manual and available("notes"){s("notes")}
    }
  }

  let separate-displays(k)=if available(k){
    let material=s(k)
    let nodes=material.at("children",default:(material,))
    let chunks=nodes.fold(([],),(out,node)=>{
      if node.func()==parbreak{out+([],)}
      else if (node.has("child") and node.child.func()==(context none).func()) or node.func() in (figure,table){
        out.slice(0,-1)+(out.last()+node,[],)
      }else{out.slice(0,-1)+(out.last()+node,)}
    }).filter(has)
    for chunk in chunks{
      pagebreak(weak:true)
      chunk
    }
  }
  let notice(c)=block(width:100%,above:8pt,below:8pt,text(size:10pt,style:"italic",c))
  if mode=="title"{titlepage(); endnotes(include-manual:false) }
  else if mode=="cover"{
    title(t:[Cover letter])
    title()
    if named{author-block();sect("Dataset use","dataset-use");sect("Generative AI statement","cover-ai");sect("Ethics approval and consent","cover-ethics");s("cover-letter");endnotes(include-manual:false)}
  }
  else if mode=="supplement"{
    title(t:[Supplementary material])
    title()
    s("supplement")
    endnotes(include-manual:false)
    if available("supplement"){refs()}
  }
  else if mode=="appendix"{
    title()
    appendix()
    endnotes(include-manual:false)
    if available("appendix"){refs()}
  }
  else{
    if named{titlepage();pagebreak(weak:true)}
    let doc=s("body")
    let pieces=if has(doc) and doc.has("children"){doc.children}else{(doc,)}
    let intro=pieces.find(v=>v!=none and v.func()==heading)
    let replace-intro=intro!=none and intro.at("depth",default:1)==1 and intro.body in ([Introduction],[INTRODUCTION])
    let front-filled=available("abstract") or meta.keywords_list.len()>0
    if not named and front-filled{
      title()
      abs()
      if available("body"){pagebreak(weak:true)}
    }
    if replace-intro{
      show heading.where(level:1):h=>if h.body in ([Introduction],[INTRODUCTION]){title()}else{h}
      flow(doc)
    }else{
      if named or not front-filled or available("body"){title()}
      if not named and not front-filled{abs()}
      flow(doc)
    }
    endnotes()
    refs()
    separate-displays("tables")
    separate-displays("figures")
    if available("appendix"){pagebreak(weak:true);appendix()}
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and (available("cover-letter") or available("dataset-use") or available("cover-ai") or available("cover-ethics")){pagebreak(weak:true);sect("Cover letter","cover-letter");sect("Dataset use","dataset-use");sect("Generative AI statement","cover-ai");sect("Ethics approval and consent","cover-ethics")}
    }else{
      if available("supplement"){notice([Supplementary material is a separate file. Select Separate supplement to export it.])}
    }
  }
}

