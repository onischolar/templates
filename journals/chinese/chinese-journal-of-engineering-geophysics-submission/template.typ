#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=(..latin-serif,..zh-fangsong)
  let ens=latin-serif
  let unit-rows=pv("author_units").split("\n")
  let rows=aa.enumerate().map(((i,a))=>{
    let v=unit-rows.at(i,default:"")
    let listed=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="")
    if listed.len()>0{listed}else if v!=""{v.split("｜").filter(s=>s!="")}else{()}
  })
  let units=rows.flatten().dedup()
  let en-auth=pv("authors_en").split("\n")
  let unit-info=aa.map(a=>a.at("affiliation_list",default:())).flatten()
  let old-en=pv("units_en").split("\n")
  let en-units=units.enumerate().map(((i,u))=>{let item=unit-info.find(x=>x.at("name",default:"")==u);let name=if item==none{""}else{item.at("name_en",default:"")};if name!=""{name}else{old-en.at(i,default:"")}})
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{en-auth.at(i,default:"")}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let v=if en{en-units.at(i,default:"")}else{u}
      if v==""{[]}else if units.len()>1{[#(i + 1). #v]}else{[#v]}
    }).filter(x=>x!=[])
    if data.len()>0{[(#data.join(if en{[; ]}else{[；]}))]}else{[]}
  }
  let has(k)=k in slots and slots.at(k)!=[]
  let row(c,size:12pt,step:18pt,font:zh,w:"regular",centred:false,justify:false,after:0pt)=block(width:100%,below:after,{
    set text(font:font,size:size,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:step - size,spacing:step - size,justify:justify)
    if centred{align(center,c)}else{c}
  })
  let field(n,value,size:12pt,step:18pt,font:zh,head:zh-sans)=if value not in ("",[],none){
    row([#text(n,font:head,weight:"bold")#value],size:size,step:step,font:font)
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.75mm,top:25.4mm,bottom:25.4mm),numbering:none,header:none,footer:none)
  set text(font:zh,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.4pt,spacing:5.4pt,justify:true)
  if meta.title!=""{row(meta.title,size:21.5pt,step:26pt,centred:true,after:9pt)}
  if aa.len()>0{
    row(people(),size:14pt,step:22pt,centred:true)
    if units.len()>0{row(affiliations(),size:10pt,step:16pt,centred:true,after:7pt)}
  }
  if has("abstract"){field([摘要：],slots.abstract,size:9pt,step:15.4pt,head:zh)}
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:9pt,step:15.4pt,head:zh)}
  if g("title_en")!=""{row(g("title_en"),size:15.5pt,step:27.5pt,font:ens,w:"bold",centred:true,after:7pt)}
  if pv("authors_en")!=""{row(people(en:true),size:15.5pt,step:23pt,font:ens,centred:true)}
  if en-units.any(x=>x!=""){row(emph(affiliations(en:true)),size:9pt,step:17pt,font:ens,centred:true,after:6pt)}
  if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:10pt,step:23pt,font:ens,head:ens)}
  if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:10pt,step:23pt,font:ens,head:ens)}
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()<=3{a.map(str).join(".")}
    else if a.len()==4{str(a.last())+")"}else{numbering("①",a.last())}
  })
  show heading: set text(font:zh,size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:17.5pt)
  show heading.where(level:2):set text(size:14pt)
  show heading: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading: set block(above:10pt,below:6pt,sticky:true)
  show figure.caption:set text(size:12pt,font:zh)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(inset:(x:3pt,y:2.5pt),stroke:none)
  show table:t=>{
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.at("columns",default:hd.children.len()),
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  slots.body
  if has("appendix"){
    let appendix-content = slots.appendix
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
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:10pt,step:15.4pt,head:zh)}
  if slots.bibliography not in (none,[]){
    heading([参考文献：],numbering:none)
    let bb=slots.bib_entries
    let tr=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
    let body=slots.bibliography
    if tr.len()>0 and bb.len()>0{
      let translated=bb.map(e=>{
          let pair=tr.find(k=>k.first()==e.key)
          if e.lang=="zh" and pair!=none{e.insert("body",[#e.body#linebreak()#text(pair.last(),font:ens)])}
          e
        })
      body=(slots.at("bib_manual", default: []) + oni-bib-default(mode:"grid",entries:translated))
    }
    render-bib(body,size:10pt,leading:6.2pt,entry-spacing:6.2pt)
  }
  if not blind{
    field([基金项目：],g("funding"),size:9pt,step:15pt,head:zh)
    if has("biography"){field([第一作者：],slots.biography,size:9pt,step:15pt,head:zh)}
    else{field([第一作者：],g("first_author"),size:9pt,step:15pt,head:zh)}
    field([通讯作者：],g("correspondence"),size:9pt,step:15pt,head:zh)
  }
}
