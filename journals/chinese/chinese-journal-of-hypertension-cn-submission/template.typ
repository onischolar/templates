#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("ethics","anonymous_ethics"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.captions
      v(4pt)
      p.body
    }else{
      p.body
      p.captions
    }
    if p.note!=none{p.note}
    p.footnotes
  })
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let units=affs.map(a=>a.name).filter(filled).dedup()
  let en-unit(u)=affs.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or en-unit(u)!=none)).dedup().map(u=>str(units.position(x=>x==u)+1))
    if filled(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("†")}]}
  }).filter(filled).join(if en{", "}else{h(1em)})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>{
    if en{[#if units.len()>1{super(str(i+1))}#en-unit(u).name_en]}
    else{[#u#if units.len()>1{super(str(i+1))}]}
  }).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,columns:1,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:12pt,font:zh-serif,bold:false,a:left,space:6pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind{
    if filled(field("funding")){notes.push([基金项目：#field("funding")])}
    if filled(field("correspondence")){notes.push([通信作者：#field("correspondence")])}
  }
  if notes.len()>0{
    footnote(numbering:_=>[],notes.join(linebreak()))
    counter(footnote).update(0)
  }
  if filled(field("article_type")){line(field("article_type"),size:10.5pt)}
  line(meta.title,size:18pt,font:zh-strong,bold:true,a:center,space:12pt,sticky:true)
  line(names(),size:12pt,a:center,sticky:true)
  line(addresses(),size:10.5pt,sticky:true)
  if filled(slot("abstract")){line([#strong[【摘要】]#slot("abstract")],size:11pt)}
  if meta.keywords_list.len()>0{line([#strong[【关键词】]#meta.keywords_list.join("；")],size:11pt)}
  if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:14pt,bold:true,space:10pt,sticky:true)}
  line(names(en:true),font:latin-serif,size:11pt,sticky:true)
  line(addresses(en:true),font:latin-serif,size:10.5pt,sticky:true)
  if filled(slot("abstract-en")){line([#strong[【Abstract】 ]#slot("abstract-en")],font:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0{line([#strong[【Key words】 ]#meta.keywords_en_list.map(k=>if k.len()>0{upper(k.at(0))+k.slice(1)}else{k}).join("；")],font:latin-serif,size:11pt)}
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if filled(field("known")) or filled(field("new_findings")){
    block(width:100%,stroke:.6pt,inset:7pt,breakable:true,{
      set par(first-line-indent:0pt,justify:true)
      if filled(field("known")){line([#strong[已有结论：]#field("known")])}
      if filled(field("new_findings")){line([#strong[本文特色：]#field("new_findings")])}
    })
  }
  if filled(field("ethics")){line([伦理与知情同意：#field("ethics")])}
  if not meta.is_blind and filled(field("conflict")){line([利益冲突：#field("conflict")])}
  if not meta.is_blind and filled(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
  if filled(slot("appendix")){
    let appendix-content = slot("appendix")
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
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([参考文献],font:zh-strong,bold:true,a:center,sticky:true)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
  }
}
