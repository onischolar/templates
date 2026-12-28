#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let authors=if meta.is_blind{()}else{meta.authors}
 let all-units=authors.map(a=>a.affiliation_list).flatten().filter(u=>u.name not in ("",none))
 let units=all-units.map(u=>u.name).dedup()
 let en-unit(n)=all-units.find(u=>u.name==n and u.at("name_en",default:"") not in ("",none))
 let en-name(a)=a.at("name_en",default:"")
 let ci=get("corresponding_index",default:none)
 let corr=if ci!=none and ci>=1 and ci<=authors.len(){authors.at(int(ci)-1)}else{authors.find(a=>a.at("corresponding",default:false))}
 let song=latin-serif+zh-serif
 let sans=zh-strong
 let kai=zh-kai
 let fang=zh-fangsong
 let size=10.3pt
 let pitch=16.6pt
 let lead=pitch - size
 let w=172.9mm
 let byline(english:false)=authors.filter(a=>not english or en-name(a) not in ("",none)).map(a=>{
  let ids=a.affiliation_list.map(u=>units.position(n=>n==u.name)).filter(n=>n!=none).map(n=>str(n+1)).dedup()
  [#if english{en-name(a)}else{a.name}#if (units.len()>1 and ids.len()>0) or (corr!=none and a==corr){super([#if units.len()>1{ids.join(",")}#if corr!=none and a==corr{text("*")}])}]
 }).join(if english{[, ]}else{[　]})
 let plain(b,fs:size,face:song,weight:"regular",style:"normal",where:left,gap:lead)=if b not in (none,[],[ ],""){
  block(width:100%,above:gap,below:gap,align(where,{
   set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
   text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight,style:style,b)
  }))
 }
 let private(label,k)=if not meta.is_blind and get(k) not in ("",none){plain([#label#get(k)],fs:7.8pt,gap:3pt)}
 set document(title:meta.title,author:authors.map(a=>a.name))
 let head=context{
  set text(font:song,size:8.8pt)
  align(if calc.odd(counter(page).get().first()){right}else{left},
   if calc.odd(counter(page).get().first()){[中国卫生政策研究]}else{[Chinese Journal of Health Policy]})
 }
 let folio=context align(if calc.odd(counter(page).get().first()){right}else{left},text(size:8.8pt,counter(page).display("1")))
 let frame=(width:210mm,height:285mm,margin:(x:18.55mm,top:21mm,bottom:18mm),header:head,header-ascent:8mm,footer:folio,footer-descent:6mm,numbering:none)
 set page(..frame,columns:2)
 set columns(gutter:7mm)
 set text(font:song,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
 set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
 set heading(numbering:"1.1")
 show heading:h=>block(width:100%,above:lead,below:lead,sticky:true,{
  set par(first-line-indent:0pt,leading:lead)
  set text(font:if h.level==3{kai}else{sans},size:if h.level==1{11.8pt}else{size},weight:if h.level==1{"bold"}else{"regular"})
  h
 })
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 set footnote.entry(separator:line(length:36mm,stroke:.45pt),clearance:10pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
 let front=block(width:100%,{
  if get("section") not in ("",none){plain([·#get("section")·],fs:13.7pt,face:zh-kai,where:right)}
  plain(meta.title,fs:20.5pt,face:sans,weight:"bold",gap:10pt)
  if get("subtitle") not in ("",none){plain([——#get("subtitle")],fs:15.7pt,face:kai,where:right)}
  if authors.len()>0{
   plain(byline(),face:fang,gap:8pt)
   for (i,u) in units.enumerate(){plain([#if units.len()>1{[#(i+1). ]}#u],face:fang,gap:3pt)}
  }
  if has("abstract"){plain([#text(font:zh-sans,weight:"bold")[【摘　要】] #slots.abstract],face:kai)}
  if meta.keywords_list.len()>0{plain([#strong[【关键词】] #meta.keywords_list.join("；")],face:kai)}
  if get("classification") not in ("",none){plain([中图分类号：#get("classification")])}
  if get("title_en") not in ("",none){plain(get("title_en"),fs:11.8pt,face:latin-serif,weight:"bold")}
  if authors.any(a=>en-name(a) not in ("",none)){plain(byline(english:true),face:latin-serif,style:"italic",gap:4pt)}
  for (i,u) in units.enumerate(){let en=en-unit(u);if en!=none{plain([#if units.len()>1{[#(i+1). ]}#en.name_en],face:latin-serif,style:"italic",gap:3pt)}}
  if has("abstract-en"){plain([#strong[【Abstract】] #slots.at("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{plain([#strong[【Key words】] #meta.keywords_en_list.join("; ")],face:latin-serif)}
 })
 let notes=if not meta.is_blind and (get("funding") not in ("",none) or get("author_bio") not in ("",none) or get("corresponding_bio") not in ("",none) or corr!=none or authors.any(a=>a.at("email",default:"") not in ("",none))){
  block(width:100%,{
   line(length:36mm,stroke:.45pt)
   private([基金项目：],"funding")
   private([作者简介：],"author_bio")
   private([通讯作者：],"corresponding_bio")
   for a in authors{if a.at("email",default:"") not in ("",none){plain([#a.name：#a.email],fs:7.8pt,gap:3pt)}}
  })
 }else{[]}
 context{
  if measure(front,width:w).height+measure(notes,width:w).height>615pt{
   set page(..frame,columns:1)
   front
   notes
  }else{
   place(top,scope:"parent",float:true,clearance:8pt,front)
   if notes!=[]{place(bottom,scope:"parent",float:true,clearance:8pt,notes)}
  }
 }
 set figure(numbering:"1",gap:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):f=>{
  set figure.caption(position:top)
  show block:set block(breakable:true)
  f
 }
 set figure.caption(separator:h(.65em))
 show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,{
  set text(font:song,size:8.8pt,weight:"bold")
  set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  c
 }))
 show figure:set block(above:10pt,below:10pt)
 set table(align:left+top,inset:(x:2.5pt,y:2.5pt),fill:none,stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:3.5pt,spacing:3.5pt)
 show table:set text(size:8.8pt)
 set math.equation(numbering:"(1)",supplement:[式])
 show math.equation.where(block:true):set block(above:lead,below:lead)
 slots.at("body",default:[])
 if has("ethics"){heading(numbering:none)[伦理声明];slots.ethics}
 if has("data-availability"){heading(numbering:none)[数据可用性];slots.at("data-availability")}
 if not meta.is_blind and has("author-contributions"){heading(numbering:none)[作者贡献];slots.at("author-contributions")}
 if not meta.is_blind and has("competing-interests"){heading(numbering:none)[利益冲突];slots.at("competing-interests")}
 if not meta.is_blind and has("acknowledgements"){heading(numbering:none)[致谢];slots.acknowledgements}
 if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
  block(width:100%,sticky:true,above:lead,below:lead,align(center,text(font:zh-sans,size:9.7pt,weight:"bold")[参 考 文 献]))
  render-bib(slots.at("bibliography",default:[]),size:8.8pt,hanging-indent:15pt,leading:4pt,entry-spacing:4pt)
 }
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
}
