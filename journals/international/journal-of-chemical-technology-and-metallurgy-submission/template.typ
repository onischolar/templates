#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:[])
  let has(v)=v not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"Manuscript")
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let affs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:22mm),numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:18pt,below:10pt)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(stroke:.5pt,align:left+top,inset:4pt)
  show table:set text(weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:6pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:8pt,below:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt)
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let private-field(n,b)=if named and has(b){
    set text(style:"italic")
    block(sticky:true,above:12pt,strong(n))
    b
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      let p=oni-parts(f)
      if f.kind not in (image,table){if not source-only{f}}
      else{
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let o=(kind:f.kind,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},numbering:f.numbering,n:n,supplement:f.supplement)
        pdf.artifact([#metadata(o)<jctm-art>])
        if not source-only{
          if f.kind==table{block(above:6pt,below:6pt)[Table #numbering(o.numbering,n) is placed on its separate sheet after the references.]}
          else{block(above:6pt,below:6pt)[Fig. #numbering(o.numbering,n) is supplied as an original image file; its caption is listed after the references.]}
        }
      }
    }
    show table:t=>{
      pdf.artifact([
        #metadata((kind:table,body:t,title:none,translated:none,n:none,numbering:none,note:none,supplement:[Table]))<jctm-art>
        #if not source-only{block(above:6pt,below:6pt)[This table is placed on its separate sheet after the references.]}
      ])
    }
    if source-only{
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jctm-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(body)
    }else{body}
  }
  let art-title(o)=if o.n!=none{
    let title=if o.title==none{[]}else{o.title}
    [#o.supplement #numbering(o.numbering,o.n). #title.]
  }
  let art-end()=context{
    let all=query(<jctm-art>).map(m=>m.value)
    let imgs=all.filter(o=>o.kind==image)
    let tabs=all.filter(o=>o.kind==table)
    if mode=="Manuscript" and (imgs.len() > 0 or has(s("figure-legends"))){
      pagebreak(weak:true)
      heading(numbering:none,[Figure captions])
      for o in imgs{
        art-title(o)
        if o.translated!=none{parbreak();o.translated}
        if o.note!=none{parbreak();o.note}
        parbreak()
      }
      s("figure-legends")
    }
    if mode=="Manuscript"{
      for o in tabs{
        pagebreak(weak:true)
        block(sticky:true,below:6pt,art-title(o))
        o.body
        if o.note!=none{block(above:6pt,o.note)}
      }
    }else if mode=="Figures"{
      for (i,o) in imgs.enumerate(){
        if i > 0{pagebreak(weak:true)}
        align(center,o.body)
        block(above:6pt,art-title(o))
        if o.translated!=none{o.translated}
        if o.note!=none{o.note}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,above:18pt,below:10pt,upper([
      #h.supplement #context numbering(h.numbering,..counter(heading).at(h.location())): #h.body
    ]))
    s("appendix")
  }
  let references()=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(numbering:none,[References])
    let manual=slots.at("bib_manual",default:none)
    if has(manual){manual}
    let languages=(bg:[Bulgarian],ru:[Russian],uk:[Ukrainian],pl:[Polish],cs:[Czech],de:[German],fr:[French],es:[Spanish],pt:[Portuguese],it:[Italian],ro:[Romanian],hu:[Hungarian],zh:[Chinese],ja:[Japanese],ko:[Korean],hr:[Croatian],el:[Greek],tr:[Turkish],ar:[Arabic])
    let entries=slots.at("bib_entries",default:()).sorted(key:e=>e.index)
    oni-bib-default(mode:"grid",entries:entries.map(e=>{
      let l=languages.at(e.lang,default:none)
      if l==none{e}else{e+(body:[#e.body [#l]])}
    }),leading:15.6pt,entry-spacing:15.6pt)
  }
  let titlepage()={
    align(center,text(weight:"bold",upper(meta.title)))
    if au.len()>0{
      align(center,{
        for (i,a) in au.enumerate(){
          a.name
          let af=a.at("affiliation",default:"")
          if has(af) and affs.len()>1{super(str(affs.position(x=>x==af)+1))}
          if a.at("corresponding",default:false){"*"}
          if i < au.len()-1{[, ]}
        }
      })
      for (i,af) in affs.enumerate(){
        [#if affs.len()>1{super(str(i+1))} #af]
        parbreak()
      }
      for a in au{
        let em=a.at("email",default:"")
        if has(em){[#em (#a.name)];parbreak()}
      }
    }
  }
  if mode=="Cover letter"{
    titlepage()
    field([Cover letter],s("cover-letter"))
  }else if mode=="Figures"{
    show footnote.entry:e=>context{if not query(<jctm-source-note>).any(m=>m.value==e.note.location()){e}}
    capture(s("abstract")+s("introduction")+s("body")+s("conclusion")+s("appendix")+s("figures")+s("tables"),source-only:true)
    art-end()
  }else{
    titlepage()
    field([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{
      parbreak()
      [*Keywords:* #meta.keywords_list.join(", ")]
    }
    let content={
      if has(s("introduction")){heading([Introduction]);s("introduction")}
      s("body")
      field([Conclusions],s("conclusion"))
      appendix()
      s("figures")
      s("tables")
    }
    if mode=="Complete"{content}else{capture(content)}
    private-field([Acknowledgments],s("acknowledgements"))
    private-field([Authors’ contributions],s("author-contributions"))
    private-field([Funding],s("funding"))
    private-field([Author note],s("author-note"))
    field([Conflict of interest],s("competing-interests"))
    field([Data availability],s("data-availability"))
    field([Ethics],s("ethics-statement"))
    references()
    if mode=="Manuscript"{art-end()}
    if mode=="Complete"{field([Figure captions],s("figure-legends"))}
    if named and has(s("cover-letter")){block(above:8pt)[The cover letter is available from Export part → Cover letter.]}
  }
}
