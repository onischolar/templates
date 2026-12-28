#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let people=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let part=m("document_part",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if part in ("main","preview") and m("line_numbers",d:true)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:15.6pt,sticky:true,width:100%)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"regular")
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:4pt,align:left+top)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"a")
  show footnote.entry:set text(size:10pt)
  let sec(k,label)=if has(s(k)){heading(numbering:none,level:1,outlined:false,label);s(k)}
  let front(label:none)={
    if has(label){heading(numbering:none,level:1,outlined:false,label)}
    if has(meta.title){block(width:100%,below:10pt,text(size:16pt,weight:"bold",meta.title))}
    if people.len()>0{
      block(width:100%,below:6pt,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,below:2pt,[#super(str(i+1)) #u])}
      for a in people.filter(a=>has(a.at("email",default:""))){block(width:100%,below:2pt,[#if a.at("corresponding",default:false){[Corresponding author: ]}#a.email])}
    }
  }
  let bib()={
    let b=s("bibliography")
    let manual=s("bib_manual")
    if has(b) or has(manual){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
      else{render-bib(manual,size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    }
  }
  let appendix(reset:true)=if has(s("appendix")){
    let contents=s("appendix")
    let pieces=contents.fields().at("children",default:(contents,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    counter(heading).update(0)
    for i in range(count){
      let letter=numbering("A",i+1)
      if reset{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      {
        set heading(numbering:(..ns)=>{
          let n=ns.pos()
          if n.len()==1{[Appendix #letter]}else{numbering("A.1",i+1,..n.slice(1))}
        },supplement:[Appendix])
        show figure.where(kind:table):set figure(numbering:n=>if reset{[#letter#numbering("I",n)]}else{numbering("I",n)})
        show figure.where(kind:image):set figure(numbering:n=>if reset{[#letter#n]}else{str(n)})
        set math.equation(numbering:n=>if reset{[(#letter#n)]}else{[(#n)]})
        if cuts.len()==0{heading(numbering:none)[Appendix A]}
        let from=if i==0{0}else{cuts.at(i)}
        let to=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        let appendix-captions=state("mmt-appendix-captions-"+letter,())
        show figure.where(kind:image):it=>{
          let p=oni-parts(it)
          p.words
          p.body
          if has(p.note){p.note}
          p.footnotes
          if has(p.title){
            appendix-captions.update(old=>old+([#p.number. #p.title#if has(p.translated){[ #p.translated]}],))
          }
        }
        pieces.slice(from,to).join()
        context{
          for cap in appendix-captions.get(){
            block(width:100%,above:4pt,below:4pt,text(size:11pt,cap))
          }
        }
      }
    }
  }
  if part in ("main","preview"){
    front()
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
    
    s("body")
    if not meta.is_blind{
      sec("acknowledgements",[Acknowledgments])
      sec("funding",[Funding])
      sec("author-contributions",[Author contributions])
    }
    sec("competing-interests",[Conflict of Interest])
    sec("data-availability",[Data Availability])
    bib()
    appendix(reset:false)
    if part=="main" and has(s("supplementary")){
      block(width:100%,above:6pt,below:6pt,[Supplementary material: export separately using Document output → Supplementary material.])
    }
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))){
    if part=="preview"{pagebreak(weak:true)}
    set par.line(numbering:none)
    front(label:[Supplementary material for:])
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    {
      set heading(numbering:none)
      show figure.where(kind:image):set figure(numbering:n=>[S-#n])
      show figure.where(kind:table):set figure(numbering:n=>[S-#numbering("I",n)])
      set math.equation(numbering:n=>[(S#n)])
      s("supplementary")
    }
    if part=="supplement" and has(s("supplementary")){bib()}
  }
  
}
