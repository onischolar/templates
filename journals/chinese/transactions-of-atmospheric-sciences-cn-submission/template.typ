#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let en-unit(u)=all.find(a=>a.name==u and ok(a.at("name_en",default:none)))
  let author-list(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let i=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or en-unit(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if ok(n){[#n#if units.len()>1 and i.len()>0{super(i.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(ok).join(if en{", "}else{"， "})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[#if units.len()>1{super(str(i+1))}#if en{en-unit(u).name_en}else{u}]).join(if en{"; "}else{"； "})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:5.25pt,spacing:5.25pt,first-line-indent:(amount:2em,all:true),justify:true)
  let line(c,size:10.5pt,font:zh-serif,weight:"regular",a:left,sticky:false,pitch:15.75pt,space:4pt)=if ok(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(3pt,pitch - size),spacing:calc.max(3pt,pitch - size),justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind{
    if ok(p("funding")){notes.push([基金项目：#p("funding")])}
    if ok(p("correspondence")){notes.push([联系人：#p("correspondence")])}
  }
  line([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],font:zh-strong,size:18pt,weight:"bold",a:center,sticky:true,pitch:26pt,space:12pt)
  if notes.len()>0{counter(footnote).update(0)}
  line(author-list(),size:10.5pt,a:center,sticky:true)
  if units.len()>0{line(addresses(),font:zh-serif,a:center,sticky:true)}
  if ok(s("abstract")){line([#strong[摘要：]#s("abstract")],space:8pt)}
  if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("； ")])}
  set heading(numbering:"1.1",supplement:[节])
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  show heading.where(level:1):set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:1):it=>{
    if it.body in ([引言],[前言],[绪论]){
      counter(heading).update(0)
      block(width:100%,sticky:true,above:10pt,below:10pt,it.body)
    }else{it}
  }
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:2):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:2):set block(sticky:true,above:0pt,below:0pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:3):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:3):set block(sticky:true,above:3pt,below:3pt)
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:4):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:4):set block(sticky:true,above:3pt,below:3pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:center+horizon,inset:(x:3pt,top:2pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.75pt,spacing:3.75pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if ok(s("body")){s("body")}
  if not meta.is_blind and ok(s("acknowledgements")){line([#strong[致谢：]#s("acknowledgements")])}
  if ok(s("appendix")){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if ok(s("bibliography")) or ok(s("bib_manual")){
    line([参考文献],font:zh-serif,size:12pt,weight:"bold",a:center,sticky:true,pitch:20pt)
    {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
      let manual=s("bib_manual")
      if manual!=none{manual}
      if slots.at("bib_entries",default:()).any(e=>e.label!=none){
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5.25pt)
      }else{
        let entries=slots.bib_entries.sorted(key:e=>((if e.lang=="zh"{0}else if e.lang=="ja"{1}else if e.lang=="en"{2}else if e.lang=="ru"{3}else{4}),e.order))
        oni-bib-default(mode:"hanging",entries:entries,leading:5.25pt)
      }
    }
  }
  line(p("title_en"),font:latin-serif,size:12pt,weight:"bold",a:center,sticky:true,space:10pt)
  line(author-list(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  if units.any(u=>en-unit(u)!=none){line(addresses(en:true),font:latin-serif,a:center,sticky:true)}
  if ok(s("abstract-en")){line([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,space:8pt)}
  if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}

}
