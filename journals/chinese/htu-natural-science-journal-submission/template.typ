#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let authors=if b{()}else{meta.authors}
  let membership(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
  let units=authors.map(membership).flatten().dedup()
  let english-unit(u)=authors.map(a=>a.at("affiliation_list",default:())).flatten().filter(v=>v.at("name",default:"")==u).map(v=>v.at("name_en",default:"")).find(v=>v!="")
  let parse(s)=s.split("\n").map(x=>x.split("｜")).filter(x=>x.len()>=2 and x.first()!="")
  let raw-groups=parse(p("affiliation_groups"));let groups=raw-groups.dedup()
  let raw-en=p("affiliation_groups_en").split("\n")
  let groups-en=groups.map(x=>raw-en.at(raw-groups.position(y=>y==x),default:"").split("｜"))
  let codes=p("author_affiliation_codes").split("\n")
  let valid=(:)
  for (i,x) in raw-groups.enumerate(){
    let n=groups.position(d=>d==x) + 1
    if x.len()==2{valid.insert(str(i + 1),str(n))}
    else{for j in range(1,x.len() - 1){let a=numbering("a",j);valid.insert(str(i + 1)+a,str(n)+a)}}
  }
  let author-en=p("authors_en").split("\n")
  let unit-en=p("affiliations_en").split("\n")
  let cn=latin-serif+zh-serif
  let hei=latin-sans+zh-sans
  let lineblock(c,n:12pt,step:15.6pt,font:cn,bold:false,centered:false,indent:0pt,just:false)=block(width:100%,{
    set text(size:n,font:font,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:indent,all:true),leading:step - n,spacing:step - n,justify:just)
    if centered{align(center,c)}else{c}
  })
  let people(en:false)=authors.enumerate().map(((i,a))=>{
    let exp=author-en.at(i,default:"");let n=if en{if exp!=""{exp}else{a.at("name_en",default:"")}}else{a.name}
    let k=if groups.len()>0{codes.at(i,default:"").replace("，",",").split(regex(" *, *")).filter(x=>x in valid).map(x=>valid.at(x)).dedup().join(",")}
      else if units.len()>1{membership(a).map(v=>str(units.position(u=>u==v)+1)).join(",")}else{""}
    if n==""{[]}else{[#n#if k!=""{super(k)}]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let sep=if en{[; ]}else{[；]}
    let joiner=if en{[, ]}else{[，]}
    let group-list=if en{groups-en}else{groups}
    if groups.len()>0{
      group-list.enumerate().map(((i,x))=>{
        if x.len() < 2 or x.first()==""{return []}
        let dept=x.slice(2).enumerate().map(((j,d))=>[#numbering("a",j + 1). #d]).join(sep)
        [#(i + 1). #x.first()#if dept!=[]{[ #dept]}#if x.at(1)!=""{joiner+x.at(1)}]
      }).filter(x=>x!=[]).join(sep)
    }else{units.enumerate().map(((i,u))=>{
      let exp=unit-en.at(i,default:"");let alt=english-unit(u);let v=if en{if exp!=""{exp}else if alt!=none{alt}else{""}}else{u}
      if v==""{[]}else{[#if units.len()>1{[#(i + 1). ]}#v]}
    }).filter(x=>x!=[]).join(sep)}
  }
  show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none)
  set text(font:cn,lang:meta.lang_code,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:3.6pt,spacing:3.6pt,justify:true)
  lineblock(meta.title,n:16pt,step:21pt,bold:true,centered:true)
  if people() not in (none, []){v(7pt);lineblock(people(),centered:true)}
  let a-cn=affiliations()
  if a-cn!=[] and a-cn!=none{v(3pt);lineblock([（#a-cn）],centered:true)}
  let footlabels=("funding":"基金项目","first_author_bio":"作者简介","correspondence":"通信作者")
  let foot=for (key,label) in footlabels{if p(key)!=""{lineblock([#label：#p(key)],n:9pt,step:12pt)}}
  if foot not in (none, []) {place(bottom,float:true,clearance:6pt,block(width:100%,{line(length:33%,stroke:.5pt);v(4pt);foot}))}
  if "abstract" in slots{v(8pt);lineblock([#strong[摘要：]#slots.abstract],indent:24pt,just:true)}
  if meta.keywords_list.len()>0{lineblock([#strong[关键词：]#meta.keywords_list.join("；")],indent:24pt)}
  let cl=if g("class_code")==""{g("classification")}else{g("class_code")}
  if cl!=""{lineblock([#strong[中图分类号：]#cl#h(2em)#strong[文献标志码：]#g("document_code")],indent:24pt)}
  v(7pt)
  set heading(numbering:"1.1")
  show heading: hh=>context{
    let n=if hh.numbering==none{[]}else{[#numbering(hh.numbering,..counter(heading).at(hh.location()))#h(.75em)]}
    block(sticky:true,width:100%,above:if hh.level==1{10pt}else{6pt},below:4pt,lineblock(n+hh.body,bold:true))
  }
  set figure.caption(separator:h(.55em))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  let cap(k)=g(k).split("\n").map(q=>q.split("｜")).filter(q=>q.len()==2)
  let ft=cap("figure_titles_en");let tt=cap("table_titles_en")
  show figure:f=>{
    show figure.caption:c=>context{
      let n=if f.numbering==none{""}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      let t=(if f.kind==table{tt}else{ft}).find(q=>q.first()==n)
      let pre=if n==""{[]}else{[ #(if f.kind==table{[表]}else if f.kind==image{[图]}else{c.supplement})#n#h(.55em)]}
      lineblock(pre+c.body,n:10.5pt,step:15.6pt,centered:true)
      if t!=none and t.last()!=""{
        lineblock([#(if f.kind==table{[Tab.]}else{[Fig.]})#n#h(.55em)#t.last()],n:10.5pt,step:15.6pt,centered:true,font:latin-serif)
      }
    }
    f
  }
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true,numbering:"(1)"):f=>if f.at("label",default:none)==none{math.equation(block:true,numbering:none,f.body)}else{f}
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(10).map(a=>a.join("")).join(sym.zws)
  slots.body
  if not b and "acknowledgements" in slots{heading([致谢],numbering:none);slots.acknowledgements}
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
    v(8pt);block(sticky:true,lineblock([参考文献],bold:true,centered:true))
    set text(size:12pt)
    {set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt);(slots.at("bib_manual", default: none))}
    oni-bib-default(entries:bib,leading:3.6pt,entry-spacing:3.6pt)
  }
  if g("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    v(12pt)
    block(sticky:true,breakable:false,{
      if g("title_en")!=""{lineblock(g("title_en"),n:14pt,step:19pt,bold:true,centered:true,font:latin-serif)}
      if people(en:true) not in (none, []){v(5pt);lineblock(people(en:true),centered:true,font:latin-serif)}
      let a-en=affiliations(en:true)
      if a-en!=[] and a-en!=none{v(3pt);lineblock([(#a-en)],centered:true,font:latin-serif)}
    })
    if "abstract-en" in slots{v(4pt);lineblock([#strong[Abstract:] #slots.at("abstract-en")],font:latin-serif,just:true)}
    if meta.keywords_en_list.len()>0{lineblock([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if "appendix" in slots{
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
        show figure.where(kind:image):set figure(numbering:"S1")
        show figure.where(kind:table):set figure(numbering:"S1")
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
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
}
