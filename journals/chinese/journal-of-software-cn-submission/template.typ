#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let authors=if b{()}else{meta.authors}
  let orgs=authors.map(a=>a.affiliation_list).flatten()
  let units=orgs.map(u=>u.name).filter(x=>x!="").dedup()
  let english-unit(u)={let a=orgs.find(x=>x.name==u and x.at("name_en",default:"")!="");if a==none{""}else{a.name_en}}
  let all-en=p("authors_en").split("\n")
  let homes-en=p("affiliations_en").split("\n")
  let song=latin-serif+zh-serif;let hei=zh-strong
  let font(c,size:9pt,face:song,weight:"regular")=text(c,size:size,font:face,weight:weight,top-edge:1em,bottom-edge:0pt)
  let row(c,size:9pt,face:song,lead:5pt,weight:"regular")=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    font(c,size:size,face:face,weight:weight)
  })
  let names(en:false)=authors.enumerate().map(((i,a))=>{
    let name=if en{all-en.at(i,default:"")}else{a.name}
    if name!=""{
      let idx=a.affiliation_list.map(u=>units.position(x=>x==u.name)).filter(x=>x!=none).map(x=>str(x + 1)).dedup().join(",")
      [#name#if idx!=""{super(idx)}]
    }else{[]}
  }).filter(x=>x!=[]).join([, #h(.5em)])
  let affiliations(en:false)={
    for (i,u) in units.enumerate(){
      let supplied=homes-en.at(i,default:"")
      let label=if en{if supplied!=""{supplied}else{english-unit(u)}}else{u}
      if label!=""{row(super(str(i + 1)) + [(#label)],size:if en{7.5pt}else{8pt},face:if en{latin-serif}else{song},lead:4pt)}
    }
  }
  let abstract(label,content,size:9pt,base:14.25pt,face:zh-kai)={
    set text(font:face,size:size,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:base - size,spacing:base - size,justify:true)
    let tagged=font(label,size:size,face:if face==latin-serif{latin-serif}else{hei},weight:"bold")
    let parts=if content.func()==[].func(){content.children}else{(content,)}
    if parts.len()>0{tagged;h(.85em);parts.join()}else{tagged}
  }
  let keyrow(label,keys,en:false)=if keys.len()>0{
    row([#font(label,size:if en{7.5pt}else{9pt},face:if en{latin-serif}else{hei},weight:"bold")#h(.85em)#keys.join("; ")],
      size:if en{7.5pt}else{9pt},face:if en{latin-serif}else{zh-kai},lead:4pt)
  }
  let header= context {
    let n=counter(page).get().first()
    set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    if n==1 {
      grid(columns:(1fr,1fr),row-gutter:3pt,
        font([软件学报　ISSN 1000-9825, CODEN RUXUEW],size:7.5pt),
        align(right,font([E-mail: jos\@iscas.ac.cn],size:7.5pt)),
        font([Journal of Software],size:7.5pt,face:latin-serif),
        align(right,font([www.jos.org.cn],size:7.5pt,face:latin-serif)))
    }else{
      let title=if g("running_title")!=""{g("running_title")}else{meta.title}
      let name=if authors.len()>0{authors.first().name}else{""}
      let cell=if calc.odd(n){[#if name!=""{[#name#if authors.len()>1{[ 等]}: ]}#title]}else{[软件学报]}
      grid(columns:(1fr,auto),column-gutter:10pt,align:left+horizon,
        font(cell,size:8pt),font(counter(page).display("1"),size:8pt,face:latin-serif))
      v(3pt);line(length:100%,stroke:.5pt)
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:522pt,height:737pt,margin:(left:41.1pt,right:41.1pt,top:62.4pt,bottom:36.8pt),
    header:header,header-ascent:32pt,footer:none)
  set text(font:song,size:9pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:18pt,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  v(4pt)
  let project=p("funding")
  row([#meta.title#if project!=""{footnote([基金项目: #project],numbering:"*")}],size:14pt,face:hei,lead:5pt,weight:"bold")
  if authors.len()>0{
    v(8pt);row(names(),size:12pt,face:zh-fangsong,lead:4pt)
    v(8pt);affiliations()
    if p("corresponding_name")!="" or p("corresponding_email")!="" {
      row([通讯作者: #p("corresponding_name")#if p("corresponding_email")!=""{[, E-mail: #p("corresponding_email")]}],size:8pt,lead:4pt)
    }
  }
  if "abstract" in slots{v(8pt);abstract([摘　要:],slots.abstract)}
  keyrow([关键词:],meta.keywords_list)
  if g("classification")!=""{row([#font([中图法分类号:],face:hei,weight:"bold") #g("classification")])}
  if p("citation_cn")!=""{v(5pt);row([中文引用格式: #p("citation_cn")],size:8pt)}
  if p("citation_en")!=""{row([英文引用格式: #p("citation_en")],size:8pt)}
  if g("title_en")!=""{
    v(12pt);row(g("title_en"),size:10.5pt,face:latin-serif,lead:5pt,weight:"bold")
    if names(en:true)!=[] {v(5pt);row(names(en:true),face:latin-serif,lead:4pt)}
    affiliations(en:true)
  }
  if "abstract-en" in slots{v(7pt);abstract([Abstract:],slots.at("abstract-en"),size:7.5pt,base:11.7pt,face:latin-serif)}
  keyrow([Key words:],meta.keywords_en_list,en:true)
  v(6pt)
  set heading(numbering:"1.1")
  show heading: hd=>context{
    let d=hd.level
    let n=if d==1{10.5pt}else{9pt}
    let gap=if d==1{8pt}else if d==2{8.8pt}else{5.25pt}
    let pre=if hd.numbering==none{[]}else{
      let num=numbering(hd.numbering,..counter(heading).at(hd.location()))
      [#if d==2{text(num,font:latin-serif.slice(0,2),weight:"bold")}else{num}#h(.6em)]
    }
    block(width:100%,sticky:true,above:gap,below:gap,row(pre+hd.body,size:n,face:if d==3{song}else if d==2{latin-serif.slice(0,2)+zh-sans}else{hei},lead:if d>=3{5.25pt}else{5pt},weight:if d>=2{"regular"}else{"bold"}))
  }
  set figure.caption(separator:h(.55em))
  show figure.caption:set text(size:9pt,font:song)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): it=>{show figure.caption:set block(sticky:true);it}
  show table:set text(font:song,size:8pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  slots.body
  if not b and "acknowledgements" in slots{heading([致谢],numbering:none);slots.acknowledgements}
  let bib=slots.at("bib_entries",default:())
  let translations=g("reference_translation").split("\n").map(line=>line.split("｜")).filter(x=>x.len()==2)
  let pair(e)=translations.find(r=>r.first()==e.key)
  if slots.at("bibliography",default:none) not in (none,[]) {
    block(sticky:true,row([References:],size:9pt,face:latin-serif,weight:"bold"))
    {
      set text(size:8pt)
      {set par(first-line-indent:0pt,leading:4pt,spacing:4pt);slots.at("bib_manual", default: none)}
      oni-bib-default(entries:bib.map(e=>{
        let t=pair(e)
        if e.lang=="zh" and t!=none{e.insert("body",text(t.last(),font:latin-serif))}
        e
      }),leading:4pt,entry-spacing:4pt)
    }
    let originals=bib.filter(e=>e.lang=="zh" and pair(e)!=none)
    if originals.len()>0{
      v(8pt);block(sticky:true,row([附中文参考文献],weight:"bold"))
      set text(size:8pt)
      oni-bib-default(entries:originals.map(e=>{let _=e.remove("target",default:none);e}),leading:4pt,entry-spacing:4pt)
    }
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
  if not b and "biography" in slots{heading([作者简介],numbering:none);slots.biography}
}
